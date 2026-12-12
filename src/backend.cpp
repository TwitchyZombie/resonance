#include "backend.h"

#include <QtEndian>
#include <algorithm>
#include <array>
#include <cmath>
#include <complex>

namespace {
constexpr int samples = 4096;
constexpr int frameBytes = samples * 2;
constexpr int bands = 64;
constexpr int wavePoints = 256;
constexpr int sampleRate = 48000;
constexpr double pi = 3.14159265358979323846;

void fft(std::array<std::complex<double>, samples> &data) {
    for (int i = 1, j = 0; i < samples; ++i) {
        int bit = samples >> 1;
        for (; j & bit; bit >>= 1)
            j ^= bit;
        j ^= bit;
        if (i < j)
            std::swap(data[i], data[j]);
    }
    for (int length = 2; length <= samples; length *= 2) {
        const auto step = std::polar(1.0, -2 * pi / length);
        for (int start = 0; start < samples; start += length) {
            std::complex<double> phase = 1;
            for (int j = 0; j < length / 2; ++j, phase *= step) {
                const auto left = data[start + j];
                const int rightIndex = start + j + length / 2;
                const auto right = phase * data[rightIndex];
                data[start + j] = left + right;
                data[rightIndex] = left - right;
            }
        }
    }
}
}

Backend::Backend(QObject *parent) : QObject(parent) {
    clearFrame();
    m_demoTimer.setInterval(33);
    connect(&m_demoTimer, &QTimer::timeout, this, &Backend::demoFrame);
    connect(&m_capture, &QProcess::readyReadStandardOutput, this, [this] {
        const auto pcm = m_capture.readAllStandardOutput();
        if (!m_demo)
            consume(pcm);
    });
    connect(&m_capture, &QProcess::readyReadStandardError, this, [this] {
        m_capture.readAllStandardError();
    });
    connect(&m_capture, &QProcess::started, this, [this] { setState(1); });
    connect(&m_capture, &QProcess::errorOccurred, this, [this] { setState(2); });
    connect(&m_capture, &QProcess::finished, this, [this] {
        if (!m_demo) {
            clearFrame();
            setState(2);
        }
    });
}

Backend::~Backend() {
    if (m_capture.state() != QProcess::NotRunning) {
        m_capture.kill();
        m_capture.waitForFinished();
    }
}

void Backend::setState(int state) {
    if (m_state == state)
        return;
    m_state = state;
    emit stateChanged();
}

void Backend::clearFrame() {
    m_pcm.clear();
    m_level = 0;
    m_spectrum = QVariantList(bands, 0.0);
    m_wave = QVariantList(wavePoints, 0.0);
    emit frameChanged();
}

void Backend::connectAudio() {
    if (m_demo) {
        setDemo(false);
        return;
    }
    if (m_capture.state() != QProcess::NotRunning) {
        m_capture.kill();
        m_capture.waitForFinished(500);
        if (m_capture.state() != QProcess::NotRunning)
            return;
    }
    clearFrame();
    setState(0);
    m_capture.start("parec", {"--raw", "--device=@DEFAULT_MONITOR@", "--format=s16le",
                              "--rate=48000", "--channels=1", "--latency-msec=25",
                              "--client-name=Resonance"});
}

void Backend::setDemo(bool enabled) {
    if (m_demo == enabled)
        return;
    m_demo = enabled;
    clearFrame();
    if (enabled) {
        m_capture.kill();
        m_capture.waitForFinished(500);
        m_demoTimer.start();
        demoFrame();
    } else {
        m_demoTimer.stop();
        connectAudio();
    }
    emit stateChanged();
}

void Backend::consume(const QByteArray &pcm) {
    m_pcm.append(pcm);
    if (m_pcm.size() < frameBytes)
        return;

    const qsizetype end = m_pcm.size() - m_pcm.size() % 2;
    const char *input = m_pcm.constData() + end - frameBytes;
    std::array<std::complex<double>, samples> transform;
    double power = 0;
    for (int i = 0; i < samples; ++i) {
        const double value = qFromLittleEndian<qint16>(input + i * 2) / 32768.0;
        const double window = 0.5 - 0.5 * std::cos(2 * pi * i / (samples - 1));
        transform[i] = value * window;
        power += value * value;
        constexpr int waveStart = samples - 3 * wavePoints;
        if (i >= waveStart && (i - waveStart) % 3 == 0)
            m_wave[(i - waveStart) / 3] = value;
    }
    // Keep overlap so the next chunk can produce a frame without waiting a full window.
    m_pcm.remove(0, end - frameBytes * 7 / 8);
    fft(transform);

    for (int band = 0; band < bands; ++band) {
        const auto bin = [](int index) {
            return int(30 * std::pow(16000.0 / 30, index / double(bands)) * samples / sampleRate);
        };
        const int first = bin(band);
        const int last = std::max(first + 1, bin(band + 1));
        double peak = 0;
        for (int i = first; i < last; ++i)
            peak = std::max(peak, std::abs(transform[i]) * 4 / samples);
        const double target = std::clamp((20 * std::log10(std::max(peak, 1e-8)) + 66) / 66, 0.0, 1.0);
        const double previous = m_spectrum[band].toDouble();
        m_spectrum[band] = std::max(target, previous * 0.83);
    }
    m_level = std::max(std::min(1.0, 2.4 * std::sqrt(power / samples)), m_level * 0.82);
    emit frameChanged();
}

void Backend::demoFrame() {
    constexpr int chunk = 1584;
    QByteArray pcm(chunk * 2, Qt::Uninitialized);
    for (int i = 0; i < chunk; ++i) {
        const double beat = std::fmod(m_time * 2, 1.0);
        const double kick = std::sin(2 * pi * (48 * m_time + 2 * (1 - std::exp(-18 * beat))))
                            * std::exp(-6 * beat);
        const double chord = std::sin(2 * pi * 110 * m_time) + 0.6 * std::sin(2 * pi * 220 * m_time)
                             + 0.3 * std::sin(2 * pi * 440 * m_time);
        const double sparkle = std::sin(2 * pi * 1800 * m_time) * std::exp(-14 * std::fmod(m_time * 4, 1.0));
        qToLittleEndian<qint16>(qint16((0.54 * kick + 0.12 * chord + 0.05 * sparkle) * 32767), pcm.data() + i * 2);
        m_time += 1.0 / sampleRate;
    }
    consume(pcm);
}

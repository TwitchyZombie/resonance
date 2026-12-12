#pragma once

#include <QByteArray>
#include <QObject>
#include <QProcess>
#include <QTimer>
#include <QVariantList>

class Backend : public QObject {
    Q_OBJECT
    Q_PROPERTY(QVariantList spectrum READ spectrum NOTIFY frameChanged)
    Q_PROPERTY(QVariantList wave READ wave NOTIFY frameChanged)
    Q_PROPERTY(qreal level READ level NOTIFY frameChanged)
    Q_PROPERTY(int state READ state NOTIFY stateChanged)
    Q_PROPERTY(bool demo READ demo WRITE setDemo NOTIFY stateChanged)

public:
    explicit Backend(QObject *parent = nullptr);
    ~Backend() override;

    QVariantList spectrum() const { return m_spectrum; }
    QVariantList wave() const { return m_wave; }
    qreal level() const { return m_level; }
    int state() const { return m_state; }
    bool demo() const { return m_demo; }
    void setDemo(bool enabled);
    Q_INVOKABLE void connectAudio();
    void consume(const QByteArray &pcm);

signals:
    void frameChanged();
    void stateChanged();

private:
    void setState(int state);
    void clearFrame();
    void demoFrame();

    QProcess m_capture;
    QTimer m_demoTimer;
    QByteArray m_pcm;
    QVariantList m_spectrum;
    QVariantList m_wave;
    qreal m_level = 0;
    int m_state = 0;
    bool m_demo = false;
    double m_time = 0;
};

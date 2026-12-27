/*
 * RENUX big-screen clock
 *
 * A deliberately small Qt 6 Widgets application.  It draws a large clock
 * and the current date on a dark background.  The window is maximized
 * rather than full-screen: on GNOME Wayland that leaves the GNOME Shell
 * top bar visible, as requested for the RENUX big screen.
 */

#include <QApplication>
#include <QColor>
#include <QDateTime>
#include <QFont>
#include <QFontDatabase>
#include <QFontMetricsF>
#include <QLinearGradient>
#include <QLocale>
#include <QPainter>
#include <QPen>
#include <QRadialGradient>
#include <QRectF>
#include <QTimer>
#include <QWidget>

#include <algorithm>

namespace {

QString preferredFontFamily()
{
    const QStringList families = QFontDatabase::families();
    const QStringList candidates = {
        QStringLiteral("Cantarell"),
        QStringLiteral("DejaVu Sans"),
        QStringLiteral("Liberation Sans"),
        QStringLiteral("Noto Sans"),
    };
    for (const QString &candidate : candidates) {
        if (families.contains(candidate, Qt::CaseInsensitive))
            return candidate;
    }
    return QFontDatabase::systemFont(QFontDatabase::GeneralFont).family();
}

QFont makeFont(const QString &family, qreal pixelSize, QFont::Weight weight)
{
    QFont font(family);
    font.setPixelSize(std::max(1, qRound(pixelSize)));
    font.setWeight(weight);
    font.setStyleStrategy(QFont::PreferAntialias);
    return font;
}

class ClockWidget final : public QWidget
{
public:
    ClockWidget()
    {
        setWindowTitle(QStringLiteral("RENUX Big Screen Clock"));
        setWindowFlag(Qt::FramelessWindowHint, true);
        setAttribute(Qt::WA_OpaquePaintEvent, true);
        setMinimumSize(640, 360);
        setCursor(Qt::BlankCursor);
        m_family = preferredFontFamily();
        m_lastTime = QTime::currentTime().toString(QStringLiteral("HH:mm:ss"));

        auto *timer = new QTimer(this);
        timer->setInterval(200);
        connect(timer, &QTimer::timeout, this, [this]() {
            const QString now = QTime::currentTime().toString(QStringLiteral("HH:mm:ss"));
            if (now != m_lastTime) {
                m_lastTime = now;
                update();
            }
        });
        timer->start();
    }

    QSize sizeHint() const override { return QSize(1920, 1080); }

protected:
    void paintEvent(QPaintEvent *) override
    {
        QPainter painter(this);
        painter.setRenderHint(QPainter::Antialiasing, true);
        painter.setRenderHint(QPainter::TextAntialiasing, true);

        const QRectF area = rect();
        const qreal width = area.width();
        const qreal height = area.height();

        QLinearGradient background(0, 0, width, height);
        background.setColorAt(0.0, QColor(5, 13, 27));
        background.setColorAt(0.55, QColor(13, 38, 66));
        background.setColorAt(1.0, QColor(4, 10, 19));
        painter.fillRect(area, background);

        QRadialGradient glow(width * 0.5, height * 0.40, width * 0.55);
        glow.setColorAt(0.0, QColor(56, 189, 248, 42));
        glow.setColorAt(1.0, QColor(56, 189, 248, 0));
        painter.fillRect(area, glow);

        const QDateTime now = QDateTime::currentDateTime();
        const QLocale english(QLocale::English, QLocale::UnitedStates);
        const QString timeText = now.time().toString(QStringLiteral("HH:mm:ss"));
        const QString dateText = english.toString(now.date(), QStringLiteral("dddd, MMMM d, yyyy"));

        QFont timeFont = makeFont(m_family, height * 0.37, QFont::DemiBold);
        QFontMetricsF timeMetrics(timeFont);
        while (timeMetrics.horizontalAdvance(timeText) > width * 0.88 && timeFont.pixelSize() > 24) {
            timeFont.setPixelSize(std::max(24, qRound(timeFont.pixelSize() * 0.92)));
            timeMetrics = QFontMetricsF(timeFont);
        }

        painter.setFont(timeFont);
        painter.setPen(QColor(248, 250, 252));
        painter.drawText(QRectF(0, height * 0.15, width, height * 0.50),
                         Qt::AlignCenter, timeText);

        const qreal lineY = height * 0.68;
        QPen linePen(QColor(34, 211, 238, 200));
        linePen.setWidthF(std::max<qreal>(1.0, height * 0.0025));
        painter.setPen(linePen);
        painter.drawLine(QPointF(width * 0.32, lineY), QPointF(width * 0.68, lineY));

        painter.setFont(makeFont(m_family, height * 0.058, QFont::Medium));
        painter.setPen(QColor(203, 213, 225));
        painter.drawText(QRectF(width * 0.06, lineY + height * 0.012, width * 0.88, height * 0.10),
                         Qt::AlignCenter, dateText);

        painter.setFont(makeFont(m_family, height * 0.028, QFont::Normal));
        painter.setPen(QColor(148, 163, 184));
        painter.drawText(QRectF(width * 0.06, height * 0.895, width * 0.88, height * 0.05),
                         Qt::AlignCenter, QStringLiteral("RENUX  ·  BIG SCREEN CLOCK"));
    }

private:
    QString m_family;
    QString m_lastTime;
};

} // namespace

int main(int argc, char *argv[])
{
    QApplication app(argc, argv);
    QApplication::setApplicationName(QStringLiteral("renux-clock"));
    QApplication::setApplicationDisplayName(QStringLiteral("RENUX Big Screen Clock"));
    QApplication::setOrganizationName(QStringLiteral("RENUX"));
    QLocale::setDefault(QLocale(QLocale::English, QLocale::UnitedStates));

    ClockWidget clock;
    clock.showMaximized();
    return app.exec();
}

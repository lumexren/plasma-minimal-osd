/*
    SPDX-FileCopyrightText: 2026 David Edmundson <davidedmundson@kde.org>
    SPDX-FileCopyrightText: 2026 Minimal Breeze OSD for KDE Plasma 6

    SPDX-License-Identifier: GPL-2.0-or-later
*/

#include "osdwindow.h"

#include <algorithm>
#include <plasmaquick/plasmashellwaylandintegration.h>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QGuiApplication>
#include <QHideEvent>
#include <QResizeEvent>
#include <QScopedValueRollback>
#include <QScreen>
#include <QShowEvent>

OsdWindow::OsdWindow()
{
    auto *waylandIntegration = PlasmaShellWaylandIntegration::get(this);
    waylandIntegration->setRole(QtWayland::org_kde_plasma_surface::role_onscreendisplay);
    waylandIntegration->setTakesFocus(false);

    setFlag(Qt::WindowDoesNotAcceptFocus, true);
    setFlag(Qt::WindowTransparentForInput, true);

    connect(this, &QWindow::screenChanged, this, &OsdWindow::updateWaylandPosition);
}

void OsdWindow::setTargetY(int y)
{
    if (m_targetY != y) {
        m_targetY = y;
        Q_EMIT targetYChanged();
        if (isVisible()) {
            applyPosition();
        }
    }
}

void OsdWindow::setBottomMargin(int margin)
{
    if (m_bottomMargin != margin) {
        m_bottomMargin = margin;
        Q_EMIT bottomMarginChanged();
        if (isVisible()) {
            applyPosition();
        }
    }
}

QScreen *OsdWindow::resolveActiveScreen() const
{
    QDBusMessage msg = QDBusMessage::createMethodCall(
        QStringLiteral("org.kde.KWin"),
        QStringLiteral("/KWin"),
        QStringLiteral("org.kde.KWin"),
        QStringLiteral("activeOutputName"));
    const QDBusMessage reply = QDBusConnection::sessionBus().call(msg, QDBus::Block, 150);
    if (reply.type() == QDBusMessage::ReplyMessage && !reply.arguments().isEmpty()) {
        const QString activeName = reply.arguments().constFirst().toString();
        if (!activeName.isEmpty()) {
            const auto screens = QGuiApplication::screens();
            for (QScreen *s : screens) {
                if (s->name() == activeName) {
                    return s;
                }
            }
        }
    }

    if (QScreen *current = screen()) {
        return current;
    }
    return QGuiApplication::primaryScreen();
}

void OsdWindow::applyPosition(bool force)
{
    if (m_applyingPosition) {
        return;
    }
    if (!force && !isVisible()) {
        return;
    }

    QScopedValueRollback<bool> guard(m_applyingPosition, true);

    QScreen *targetScreen = resolveActiveScreen();
    if (!targetScreen) {
        return;
    }

    if (screen() != targetScreen) {
        setScreen(targetScreen);
    }

    const QRect sGeom = targetScreen->geometry();
    const int maxX = sGeom.x() + std::max(0, sGeom.width() - width());
    const int maxY = sGeom.y() + std::max(0, sGeom.height() - height());
    const int rawX = sGeom.x() + (sGeom.width() - width()) / 2;
    const int rawY = (m_targetY >= 0)
        ? (sGeom.y() + m_targetY)
        : (sGeom.y() + sGeom.height() - height() - m_bottomMargin);
    const QPoint pos(std::clamp(rawX, sGeom.x(), maxX),
                     std::clamp(rawY, sGeom.y(), maxY));

    if (!force && m_hasAppliedPosition && m_lastAppliedScreen == targetScreen && m_lastAppliedPosition == pos) {
        return;
    }

    m_lastAppliedScreen = targetScreen;
    m_lastAppliedPosition = pos;
    m_hasAppliedPosition = true;

    setPosition(pos);
    PlasmaShellWaylandIntegration::get(this)->setPosition(pos);
}

void OsdWindow::updateWaylandPosition()
{
    applyPosition();
}

void OsdWindow::showEvent(QShowEvent *event)
{
    PlasmaQuick::PlasmaWindow::showEvent(event);
    applyPosition(true);
}

void OsdWindow::hideEvent(QHideEvent *event)
{
    PlasmaQuick::PlasmaWindow::hideEvent(event);
    m_hasAppliedPosition = false;
}

void OsdWindow::resizeEvent(QResizeEvent *event)
{
    PlasmaQuick::PlasmaWindow::resizeEvent(event);
    applyPosition();
}

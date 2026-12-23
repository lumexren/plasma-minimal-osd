/*
    SPDX-FileCopyrightText: 2014 Martin Klapetek <mklapetek@kde.org>
    SPDX-FileCopyrightText: 2026 David Edmundson <davidedmundson@kde.org>
    SPDX-FileCopyrightText: 2026 Minimal Breeze OSD for KDE Plasma 6

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick

import org.kde.plasma.workspace.osd

OsdWindow {
    id: window

    LayoutMirroring.enabled: Application.layoutDirection === Qt.RightToLeft
    LayoutMirroring.childrenInherit: true

    property alias timeout: osd.timeout
    property alias osdValue: osd.osdValue
    property alias osdMaxValue: osd.osdMaxValue
    property alias osdAdditionalText: osd.osdAdditionalText
    property alias icon: osd.icon
    property alias showingProgress: osd.showingProgress

    readonly property real maxContentWidth: Screen.desktopAvailableWidth > 0 ? Screen.desktopAvailableWidth / 2 : 600

    width: Math.min(window.maxContentWidth, window.mainItem.implicitWidth) + window.leftPadding + window.rightPadding
    height: window.mainItem.implicitHeight + window.topPadding + window.bottomPadding
    bottomMargin: 70

    onOsdValueChanged: {
        if (window.visible) {
            window.updateWaylandPosition();
        }
    }
    onOsdAdditionalTextChanged: {
        if (window.visible) {
            window.updateWaylandPosition();
        }
    }
    onShowingProgressChanged: {
        if (window.visible) {
            window.updateWaylandPosition();
        }
    }

    mainItem: OsdItem {
        id: osd
    }
}

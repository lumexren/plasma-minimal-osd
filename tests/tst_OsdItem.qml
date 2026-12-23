/*
    SPDX-FileCopyrightText: 2026 Minimal Breeze OSD for KDE Plasma 6

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtTest
import org.kde.kirigami as Kirigami
import ".."

Item {
    width: 600
    height: 400

    OsdItem {
        id: osdItem
    }

    TestCase {
        name: "OsdItemTests"
        when: windowShown

        function init() {
            osdItem.timeout = 1800;
            osdItem.osdValue = undefined;
            osdItem.osdMaxValue = 100;
            osdItem.osdAdditionalText = "";
            osdItem.icon = "";
            osdItem.showingProgress = false;
        }

        function findChildrenByType(item, predicate, results) {
            for (let i = 0; i < item.children.length; ++i) {
                const child = item.children[i];
                if (predicate(child)) {
                    results.push(child);
                }
                findChildrenByType(child, predicate, results);
            }
        }

        function test_progress_ratio_and_clamping() {
            osdItem.showingProgress = true;
            osdItem.osdMaxValue = 100;

            osdItem.osdValue = 0;
            compare(osdItem.numericValue, 0);
            compare(osdItem.currentRatio, 0);

            osdItem.osdValue = 50;
            compare(osdItem.numericValue, 50);
            compare(osdItem.currentRatio, 0.5);

            osdItem.osdValue = 100;
            compare(osdItem.numericValue, 100);
            compare(osdItem.currentRatio, 1.0);

            osdItem.osdMaxValue = 150;
            osdItem.osdValue = 150;
            compare(osdItem.numericValue, 150);
            compare(osdItem.currentRatio, 1.0);

            osdItem.osdValue = -10;
            compare(osdItem.numericValue, 0);
            compare(osdItem.currentRatio, 0);

            osdItem.osdValue = "invalid";
            compare(osdItem.numericValue, 0);
            compare(osdItem.currentRatio, 0);

            osdItem.osdValue = 50;
            osdItem.osdMaxValue = 0;
            compare(osdItem.currentRatio, 0);
        }

        function test_bar_color_thresholds() {
            osdItem.showingProgress = true;
            osdItem.osdMaxValue = 150;

            osdItem.osdValue = 80;
            compare(osdItem.barColor, Kirigami.Theme.highlightColor);

            osdItem.osdValue = 100;
            compare(osdItem.barColor, Kirigami.Theme.highlightColor);

            osdItem.osdValue = 115;
            compare(osdItem.barColor, Kirigami.Theme.neutralTextColor);

            osdItem.osdValue = 125;
            compare(osdItem.barColor, Kirigami.Theme.neutralTextColor);

            osdItem.osdValue = 130;
            compare(osdItem.barColor, Kirigami.Theme.negativeTextColor);
        }

        function test_effective_icon_mapping() {
            osdItem.showingProgress = true;
            osdItem.icon = "audio-volume-high";
            osdItem.osdValue = 0;
            compare(osdItem.effectiveIcon, "audio-volume-muted");

            osdItem.osdValue = 40;
            compare(osdItem.effectiveIcon, "audio-volume-high");

            osdItem.icon = "video-display-brightness";
            osdItem.osdValue = 50;
            compare(osdItem.effectiveIcon, "brightness-low");

            osdItem.osdValue = 51;
            compare(osdItem.effectiveIcon, "brightness-high");

            osdItem.icon = "keyboard-layout";
            osdItem.osdValue = 0;
            compare(osdItem.effectiveIcon, "keyboard-layout");
        }

        function test_text_mode_fallback_and_plaintext() {
            osdItem.showingProgress = false;
            osdItem.osdAdditionalText = "Fallback Text";

            const textItems = [];
            findChildrenByType(osdItem, function(c) { return c.hasOwnProperty("textFormat"); }, textItems);
            verify(textItems.length >= 3, "Expected deviceLabel, percentText, and textLabel");
            for (let i = 0; i < textItems.length; ++i) {
                compare(textItems[i].textFormat, Text.PlainText);
            }

            osdItem.osdValue = "Primary <b>Text</b>";
            let label = null;
            for (let i = 0; i < textItems.length; ++i) {
                if (textItems[i].text === "Primary <b>Text</b>") {
                    label = textItems[i];
                    break;
                }
            }
            verify(label !== null, "Expected textLabel to display osdValue");

            osdItem.osdValue = "";
            compare(label.text, "Fallback Text");

            osdItem.osdValue = null;
            compare(label.text, "Fallback Text");

            osdItem.osdValue = undefined;
            compare(label.text, "Fallback Text");
        }

        function test_subtitle_and_dimensions() {
            osdItem.showingProgress = true;
            osdItem.osdAdditionalText = "";
            compare(osdItem.hasSubtitle, false);
            compare(osdItem.implicitHeight, 42);
            verify(osdItem.implicitWidth >= 300);

            osdItem.osdAdditionalText = "Primary Monitor";
            compare(osdItem.hasSubtitle, true);
            compare(osdItem.implicitHeight, 52);
            verify(osdItem.implicitWidth >= 320);
        }
    }
}

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: page
    property var backend: null
    property Item backdropSource: null
    property var rows: []
    property var assets: []
    property string message: ""
    property bool success: true

    function refresh() {
        if (!backend) return
        rows = backend.getLocationOverview()
        assets = backend.getAssets("", "", "", "")
        if (categoryCombo.count > 0 && categoryCombo.currentIndex < 0)
            categoryCombo.currentIndex = 0
    }

    function selectedAssetId() {
        if (assetCombo.currentIndex <= 0) return 0
        let selected = 0
        for (let i = 0; i < assets.length; ++i) {
            if (categoryCombo.currentText === "" || assets[i].category === categoryCombo.currentText) {
                ++selected
                if (selected === assetCombo.currentIndex)
                    return Number(assets[i].asset_id)
            }
        }
        return 0
    }

    Component.onCompleted: refresh()

    ColumnLayout {
        anchors.fill: parent
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
                spacing: 3
                Text {
                    text: backend ? backend.translateText("Locations", backend.language) : "Locations"
                    color: backend ? backend.themeColor("#FFFFFF", backend.theme) : "white"
                    font.pixelSize: 29 * (backend ? backend.fontScale : 1)
                    font.bold: true
                }
                Text {
                    text: "Manage campus buildings, floors, rooms and assigned assets."
                    color: "#DCE8F6"
                    font.pixelSize: 13
                }
            }
            Item { Layout.fillWidth: true }
            GlassButton {
                label: "Refresh"
                backdropSource: page.backdropSource
                Layout.preferredWidth: 112
                Layout.preferredHeight: 40
                onClicked: { page.message = ""; refresh() }
            }
        }

        GlassPanel {
            Layout.fillWidth: true
            Layout.preferredHeight: 326
            Layout.minimumHeight: 326
            backdropSource: page.backdropSource
            glassTint: 0.10
            radius: 18

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 10

                Text {
                    text: "ADD LOCATION / ASSIGN ASSET"
                    color: "white"
                    font.pixelSize: 13
                    font.bold: true
                    font.letterSpacing: 1
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    columnSpacing: 16
                    rowSpacing: 8

                    Text { text: "Building"; color: "#E5EEF9"; font.pixelSize: 13; Layout.preferredWidth: 112; verticalAlignment: Text.AlignVCenter }
                    GlassField {
                        id: buildingField
                        Layout.fillWidth: true
                        placeholderText: "e.g. Academic Building 1"
                        selectByMouse: true
                    }

                    Text { text: "Floor No."; color: "#E5EEF9"; font.pixelSize: 13; Layout.preferredWidth: 112; verticalAlignment: Text.AlignVCenter }
                    GlassField {
                        id: floorField
                        Layout.fillWidth: true
                        placeholderText: "e.g. 3 / Ground"
                        selectByMouse: true
                    }

                    Text { text: "Room No."; color: "#E5EEF9"; font.pixelSize: 13; Layout.preferredWidth: 112; verticalAlignment: Text.AlignVCenter }
                    GlassField {
                        id: roomField
                        Layout.fillWidth: true
                        placeholderText: "e.g. 305"
                        selectByMouse: true
                    }

                    Text { text: "Asset Category"; color: "#E5EEF9"; font.pixelSize: 13; Layout.preferredWidth: 112; verticalAlignment: Text.AlignVCenter }
                    GlassCombo {
                        id: categoryCombo
                        Layout.fillWidth: true
                        model: {
                            let values = []
                            for (let i = 0; i < assets.length; ++i) {
                                let category = String(assets[i].category || "").trim()
                                if (category !== "" && values.indexOf(category) < 0)
                                    values.push(category)
                            }
                            values.sort()
                            return values
                        }
                        onCurrentIndexChanged: assetCombo.currentIndex = 0
                    }

                    Text { text: "Asset Info"; color: "#E5EEF9"; font.pixelSize: 13; Layout.preferredWidth: 112; verticalAlignment: Text.AlignVCenter }
                    GlassCombo {
                        id: assetCombo
                        Layout.fillWidth: true
                        model: {
                            let values = ["No asset assignment"]
                            for (let i = 0; i < assets.length; ++i) {
                                if (categoryCombo.currentText === "" || assets[i].category === categoryCombo.currentText) {
                                    let code = String(assets[i].asset_code || "")
                                    let name = String(assets[i].asset_name || "")
                                    values.push((code !== "" ? code + " — " : "") + name)
                                }
                            }
                            return values
                        }
                    }
                }

                Item { Layout.fillHeight: true; Layout.minimumHeight: 0 }

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        Layout.fillWidth: true
                        text: page.message
                        color: page.success ? "#9DE8C2" : "#FFAAAA"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                        visible: page.message !== ""
                    }
                    GlassButton {
                        label: "Save Location"
                        primary: true
                        backdropSource: page.backdropSource
                        Layout.preferredWidth: 150
                        Layout.preferredHeight: 42
                        onClicked: {
                            if (!backend) return
                            let result = backend.saveLocation(
                                buildingField.text,
                                floorField.text,
                                roomField.text,
                                selectedAssetId()
                            )
                            page.success = result.success
                            page.message = result.message
                            if (result.success) {
                                buildingField.clear()
                                floorField.clear()
                                roomField.clear()
                                assetCombo.currentIndex = 0
                                refresh()
                            }
                        }
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Text {
                text: "LOCATION DIRECTORY"
                color: "white"
                font.pixelSize: 14
                font.bold: true
                font.letterSpacing: 1
            }
            Item { Layout.fillWidth: true }
            Text {
                text: rows.length + (rows.length === 1 ? " location" : " locations")
                color: "#DCE8F6"
                font.pixelSize: 12
            }
        }

        GlassPanel {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 190
            backdropSource: page.backdropSource
            glassTint: 0.09
            radius: 18

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 0

                // Header and every data row share identical column proportions.
                RowLayout {
                    id: headerRow
                    Layout.fillWidth: true
                    Layout.preferredHeight: 38
                    spacing: 8

                    Repeater {
                        model: [
                            { label: "Building", ratio: 0.20 },
                            { label: "Floor No.", ratio: 0.105 },
                            { label: "Room No.", ratio: 0.105 },
                            { label: "Asset Category", ratio: 0.17 },
                            { label: "Asset Info", ratio: 0.27 },
                            { label: "Action", ratio: 0.15 }
                        ]
                        delegate: Text {
                            Layout.preferredWidth: headerRow.width * modelData.ratio - 7
                            Layout.minimumWidth: 0
                            Layout.fillHeight: true
                            text: modelData.label
                            color: "#A9DFFF"
                            font.bold: true
                            font.pixelSize: 11
                            verticalAlignment: Text.AlignVCenter
                            elide: Text.ElideRight
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: "#55FFFFFF"
                }

                ListView {
                    id: locationList
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 3
                    model: page.rows

                    delegate: RowLayout {
                        width: locationList.width
                        height: 52
                        spacing: 8

                        Text {
                            Layout.preferredWidth: locationList.width * 0.20 - 7
                            Layout.minimumWidth: 0
                            text: modelData.building || "—"
                            color: "white"
                            elide: Text.ElideRight
                            verticalAlignment: Text.AlignVCenter
                            font.pixelSize: 12
                        }
                        Text {
                            Layout.preferredWidth: locationList.width * 0.105 - 7
                            Layout.minimumWidth: 0
                            text: modelData.floor || "—"
                            color: "#E3ECF8"
                            elide: Text.ElideRight
                            verticalAlignment: Text.AlignVCenter
                            font.pixelSize: 12
                        }
                        Text {
                            Layout.preferredWidth: locationList.width * 0.105 - 7
                            Layout.minimumWidth: 0
                            text: modelData.room || "—"
                            color: "#E3ECF8"
                            elide: Text.ElideRight
                            verticalAlignment: Text.AlignVCenter
                            font.pixelSize: 12
                        }
                        Text {
                            Layout.preferredWidth: locationList.width * 0.17 - 7
                            Layout.minimumWidth: 0
                            text: modelData.asset_categories || "—"
                            color: "#E3ECF8"
                            elide: Text.ElideRight
                            verticalAlignment: Text.AlignVCenter
                            font.pixelSize: 11
                        }
                        Text {
                            Layout.preferredWidth: locationList.width * 0.27 - 7
                            Layout.minimumWidth: 0
                            text: modelData.asset_info || "No asset assigned"
                            color: "#E3ECF8"
                            elide: Text.ElideRight
                            verticalAlignment: Text.AlignVCenter
                            font.pixelSize: 11
                        }
                        GlassButton {
                            label: "Delete"
                            backdropSource: page.backdropSource
                            Layout.preferredWidth: locationList.width * 0.15 - 7
                            Layout.minimumWidth: 66
                            Layout.preferredHeight: 38
                            onClicked: {
                                let result = backend.deleteLocation(modelData.location_id)
                                page.success = result.success
                                page.message = result.message
                                refresh()
                            }
                        }
                    }
                }

                Text {
                    visible: page.rows.length === 0
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: 12
                    text: "No locations added yet. Use the form above to create one."
                    color: "#DCE8F6"
                    font.pixelSize: 12
                }
            }
        }
    }
}

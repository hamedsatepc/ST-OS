cmake_minimum_required(VERSION 3.25)

project(STOS VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)

find_package(Qt6 6.4 REQUIRED COMPONENTS Quick WebEngineQuick)

qt_standard_project_setup(REQUIRES 6.4)

qt_add_executable(st-os
    src/main.cpp
    src/filesystemmodel.cpp
    src/filesystemmodel.h
)

qt_add_qml_module(st-os
    URI STOS
    VERSION 1.0
    QML_FILES
        qml/Main.qml
        qml/STBrowser.qml
        qml/STFileManager.qml
        qml/STThisPC.qml
        qml/STDiskManagement.qml
        qml/STAppHub.qml
        icons/files.svg
        icons/settings.svg
        icons/terminal.svg
        icons/disk.svg
        icons/monitor.svg
        icons/browser.svg
        icons/calculator.svg
        icons/editor.svg
        icons/calendar.svg
        icons/clock.svg
        icons/pdf.svg
        icons/archive.svg
        icons/photos.svg
        icons/music.svg
        icons/video.svg
        icons/screenshot.svg
        icons/backup.svg
        icons/recovery.svg
        icons/network.svg
        icons/bluetooth.svg
        icons/store.svg
        icons/hardware.svg
        icons/power.svg
        icons/remote.svg
        icons/update.svg
        icons/ai.svg
        icons/code.svg
        icons/clipboard.svg
        icons/camera.svg
        icons/mail.svg
        icons/recorder.svg
        icons/this-pc.svg
        icons/about.svg
        qml/STWallpaper.qml
)

target_link_libraries(st-os PRIVATE Qt6::Quick Qt6::WebEngineQuick)

install(TARGETS st-os
    BUNDLE DESTINATION .
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)

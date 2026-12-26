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
        qml/STWallpaper.qml
)

target_link_libraries(st-os PRIVATE Qt6::Quick Qt6::WebEngineQuick)

install(TARGETS st-os
    BUNDLE DESTINATION .
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)

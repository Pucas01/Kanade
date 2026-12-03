cmake_minimum_required(VERSION 3.24)
project(Kanade VERSION 0.12.0 LANGUAGES CXX)

if(NOT CMAKE_SYSTEM_NAME STREQUAL "Linux")
    message(FATAL_ERROR "Kanade currently supports Linux only")
endif()

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)

include(CheckIPOSupported)
check_ipo_supported(RESULT ipo)
if(ipo)
    set(CMAKE_INTERPROCEDURAL_OPTIMIZATION_RELEASE ON)
endif()

find_package(Qt6 6.8 REQUIRED COMPONENTS
    Core
    Concurrent
    Gui
    Quick
    Qml
    QuickControls2
    Multimedia
    Network
    DBus
    Svg
    WebSockets
)
qt_policy(SET QTP0004 NEW)

file(GLOB_RECURSE sources CONFIGURE_DEPENDS RELATIVE "${CMAKE_CURRENT_SOURCE_DIR}" src/*.cpp src/*.h)
qt_add_executable(kanade ${sources})

target_include_directories(kanade PRIVATE src)

target_link_libraries(kanade PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Quick
    Qt6::Qml
    Qt6::QuickControls2
    Qt6::Multimedia
    Qt6::Network
    Qt6::DBus
    Qt6::Svg
    Qt6::Concurrent
    Qt6::WebSockets
)

target_compile_options(kanade PRIVATE
    -Wall -Wextra -Wpedantic
    "$<$<CONFIG:Release>:-Oz;-ffunction-sections;-fdata-sections>"
    -fno-exceptions
)
target_link_options(kanade PRIVATE
    "$<$<CONFIG:Release>:-Oz;-Wl,--gc-sections;-Wl,-z,pack-relative-relocs>"
)
set_target_properties(kanade PROPERTIES
    CXX_VISIBILITY_PRESET hidden
    VISIBILITY_INLINES_HIDDEN YES
    QT_QMLCACHEGEN_ARGUMENTS "--only-bytecode"
)

set_source_files_properties(qml/material/Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

file(GLOB_RECURSE qml_files CONFIGURE_DEPENDS RELATIVE "${CMAKE_CURRENT_SOURCE_DIR}" qml/*.qml)
qt_add_qml_module(kanade
    URI KanadeUi
    VERSION 1.0
    NO_PLUGIN
    NO_RESOURCE_TARGET_PATH
    DISCARD_QML_CONTENTS
    RESOURCE_PREFIX "/"
    QML_FILES ${qml_files}
)

file(GLOB icons CONFIGURE_DEPENDS RELATIVE "${CMAKE_CURRENT_SOURCE_DIR}" assets/icons/*.svg)
qt_add_resources(kanade assets
    PREFIX "/"
    FILES ${icons}
    OPTIONS --compress 19 --threshold 0
)

if(CMAKE_BUILD_TYPE STREQUAL "Release")
    add_custom_command(TARGET kanade POST_BUILD
        COMMAND ${CMAKE_STRIP} --strip-unneeded $<TARGET_FILE:kanade>
    )
endif()

include(GNUInstallDirs)
install(TARGETS kanade RUNTIME DESTINATION bin)
install(FILES helper/catalog.py helper/online_artwork.py helper/requirements.txt DESTINATION lib/kanade)
install(FILES assets/kanade.desktop DESTINATION share/applications)
install(FILES assets/kanade.png DESTINATION share/icons/hicolor/512x512/apps)
install(FILES assets/io.github.Pucas01.Kanade.metainfo.xml DESTINATION share/metainfo)
install(FILES LICENSE NOTICE licenses/MaterialSymbols-LICENSE.txt DESTINATION share/licenses/kanade)

set (CMAKE_CXX_STANDARD 20)

set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Widgets)

set(HEADERS
        dialogs/allocatememorydialog.h
        dialogs/createprocessdialog.h
        listitems/memoryblockitem.h
        menus/memoryblockmenu.h
        menus/processmenu.h
        processestablewidget.h
        reorderablelistwidget.h
        )
set(SOURCES
        dialogs/allocatememorydialog.cpp
        dialogs/createprocessdialog.cpp
        listitems/memoryblockitem.cpp
        menus/memoryblockmenu.cpp
        menus/processmenu.cpp
        processestablewidget.cpp
        reorderablelistwidget.cpp
        resourceshelper.cpp
        )
set(FORMS
        dialogs/allocatememorydialog.ui
        dialogs/createprocessdialog.ui
        )
set(RESOURCES resources.qrc)

add_library(widgets STATIC ${HEADERS} ${SOURCES} ${FORMS} ${RESOURCES})

target_include_directories(widgets PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}")
target_include_directories(widgets PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}/../3rdparty")

target_link_libraries(widgets PUBLIC schedulers)
target_link_libraries(widgets PUBLIC qtutils)
target_link_libraries(widgets PUBLIC Qt6::Core Qt6::Gui Qt6::Widgets)

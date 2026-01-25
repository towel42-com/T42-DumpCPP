cmake_minimum_required(VERSION 3.22)

SET(CMAKE_MODULE_PATH ${CMAKE_MODULE_PATH} ${CMAKE_CURRENT_LIST_DIR} PARENT_SCOPE )

project( T42-dumpcpp )

find_package( Qt6 COMPONENTS Core Widgets Gui AxContainer REQUIRED )

add_executable( T42-dumpcpp
            main.cpp
            MetaUtils.cpp
            MetaUtils.h
            moc.cpp
            moc.h
            utils.cpp
            utils.h
            FindFileForTypeID.cmake
            FindGit.cmake
            include.cmake
            CMakeLists.txt
)

target_link_libraries( T42-dumpcpp
    PRIVATE
        Qt6::Widgets
        Qt6::AxContainer
        Qt6::Gui
        Qt6::CorePrivate
)

target_compile_definitions( T42-dumpcpp PUBLIC
    QT_ASCII_CAST_WARNINGS 
    QT_NO_CAST_TO_ASCII
)

set ( DEBUG_PATH 
        "%PATH%;${QT6_INSTALL_PREFIX}/bin"
        )

set_target_properties( T42-dumpcpp PROPERTIES
                                    VS_DEBUGGER_WORKING_DIRECTORY "$<TARGET_FILE_DIR:T42-dumpcpp>" 
                                    VS_DEBUGGER_COMMAND "$<TARGET_FILE:T42-dumpcpp>" 
                                    VS_DEBUGGER_ENVIRONMENT "PATH=${DEBUG_PATH}" 
                                    )

target_include_directories( T42-dumpcpp PUBLIC ${CMAKE_BINARY_DIR} )

if ( EXISTS ${QT6_INSTALL_PREFIX}/include/QtCore/${Qt6_VERSION}/QtCore/private/qmetaobject_p.h )
    target_include_directories( T42-dumpcpp PUBLIC ${QT6_INSTALL_PREFIX}/include/QtCore/${Qt6_VERSION}/ )
    target_include_directories( T42-dumpcpp PUBLIC ${QT6_INSTALL_PREFIX}/include/QtCore/${Qt6_VERSION}/QtCore/ )
else()
     MESSAGE( FATAL_ERROR 
"Could not find qmetaobject_p.h at
    '${QT6_INSTALL_PREFIX}/include/QtCore/${Qt6_VERSION}/QtCore/private/qmetaobject_p.h'" )
endif()

FIND_PROGRAM(GIT_EXE_EXECUTABLE git DOC "GIT command line client")
IF( ( NOT EXISTS "${GIT_EXE_EXECUTABLE}" ) OR ( NOT IS_EXECUTABLE "${GIT_EXE_EXECUTABLE}" ) )
    message( FATAL_ERROR "Could not find git")
endif()

EXECUTE_PROCESS(
            COMMAND 
                ${GIT_EXE_EXECUTABLE} -C "${CMAKE_SOURCE_DIR}" 
                    describe --abbrev=8 --exclude \* --always
                    OUTPUT_VARIABLE _T42_GIT_VERSION 
                    ERROR_VARIABLE _ERROR
                    OUTPUT_STRIP_TRAILING_WHITESPACE
                    ERROR_STRIP_TRAILING_WHITESPACE
)

#message( STATUS "_T42_GIT_VERSION=${_T42_GIT_VERSION}")

target_compile_definitions( T42-dumpcpp PUBLIC
    T42_GIT_VERSION=\"${_T42_GIT_VERSION}\"
)

INSTALL( TARGETS ${PROJECT_NAME} RUNTIME DESTINATION . )
INSTALL( FILES ${CMAKE_CURRENT_BINARY_DIR}/$<CONFIG>/${PROJECT_NAME}.pdb DESTINATION . CONFIGURATIONS Debug RelWithDebInfo )

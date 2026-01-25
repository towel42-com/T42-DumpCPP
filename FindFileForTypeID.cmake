# The MIT License (MIT)
#
# Copyright (c) 2017 Nathan Osman
# Copyright (c) 2020-2021 Scott Aron Bloom - Work on linux and mac
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sub-license, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in
# all copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.

SET(CMAKE_MODULE_PATH ${CMAKE_CURRENT_LIST_DIR} ${CMAKE_MODULE_PATH})

#message( STATUS "DUMPCPP_EXECUTABLE=${DUMPCPP_EXECUTABLE}" )
#message( STATUS "DUMPCPP_VERSION=${DUMPCPP_VERSION}" )
#message( STATUS "DUMPCPP_TYPE=${DUMPCPP_TYPE}" )

#if( DUMPCPP_EXECUTABLE AND NOT EXISTS ${DUMPCPP_EXECUTABLE} )
#    MESSAGE( WARNING "'${DUMPCPP_EXECUTABLE}' no longer exists" )
#    UNSET( DUMPCPP_EXECUTABLE CACHE )
#    UNSET( DUMPCPP_VERSION CACHE )
#    UNSET( DUMPCPP_TYPE CACHE )
#endif()

function( FindDumpCPPExec EXEC_VAR TYPE_VAR QUIET LOCATION_PATH )
    if ( NOT QUIET )
        message( CHECK_START "    FindDumpCPPExec - Checking: ${LOCATION_PATH}" )
    endif()
    
    find_program(_EXEC
        NAMES 
            T42-dumpcpp sab_dumpcpp
        PATHS
            ${LOCATION_PATH} 
        NO_DEFAULT_PATH
        NO_CACHE
    )

    if( _EXEC )
        if ( NOT QUIET )
            file( TIMESTAMP ${_EXEC} TS)
            message( CHECK_PASS "FindDumpCPPExec - passed - ${TS}" )
        endif()
        set( ${EXEC_VAR} ${_EXEC} PARENT_SCOPE )
        
        if ( "${LOCATION_PATH}" STREQUAL "${CMAKE_INSTALL_PREFIX}" )
            SET( ${TYPE_VAR} "install" PARENT_SCOPE)
        else()
            cmake_path(GET _EXEC PARENT_PATH _parent)
            cmake_path(GET _parent FILENAME leafDir)
            SET( ${TYPE_VAR} ${leafDir} PARENT_SCOPE)
        endif()
    else()
        if ( NOT QUIET )
            message( CHECK_FAIL "FindDumpCPPExec - failed not found" )
        endif()
    endif()
endfunction()

function(FindDumpCPP EXEC_VAR VERSION_VAR DUMPCPP_TYPE_VAR QUIET)
    if ( NOT QUIET )
        message( CHECK_START "FindDumpCPP" )
    endif()
    
    FindDumpCPPExec( CURR_DUMPCPP_EXECUTABLE CURR_DUMPCPP_TYPE ${QUIET} ${CMAKE_BINARY_DIR}/T42-DumpCPP/RelWithDebInfo )
    
    FindDumpCPPExec( CURR_DUMPCPP_EXECUTABLE CURR_DUMPCPP_TYPE ${QUIET} ${CMAKE_BINARY_DIR}/T42-DumpCPP/Release )
    if ( CURR_DUMPCPP_EXECUTABLE )
        if ( ( NOT DUMPCPP_EXECUTABLE ) OR ( "${CURR_DUMPCPP_EXECUTABLE}" IS_NEWER_THAN "${DUMPCPP_EXECUTABLE}" ) )
            SET( DUMPCPP_EXECUTABLE ${CURR_DUMPCPP_EXECUTABLE} )
            SET( DUMPCPP_TYPE ${CURR_DUMPCPP_TYPE} )
        endif()
    endif()
    
    FindDumpCPPExec( CURR_DUMPCPP_EXECUTABLE CURR_DUMPCPP_TYPE ${QUIET} ${CMAKE_BINARY_DIR}/T42-DumpCPP/MinSizeRel )
    if ( CURR_DUMPCPP_EXECUTABLE )
        if ( ( NOT DUMPCPP_EXECUTABLE ) OR ( "${CURR_DUMPCPP_EXECUTABLE}" IS_NEWER_THAN "${DUMPCPP_EXECUTABLE}" ) )
            SET( DUMPCPP_EXECUTABLE ${CURR_DUMPCPP_EXECUTABLE} )
            SET( DUMPCPP_TYPE ${CURR_DUMPCPP_TYPE} )
        endif()
    endif()

    FindDumpCPPExec( CURR_DUMPCPP_EXECUTABLE CURR_DUMPCPP_TYPE ${QUIET} ${CMAKE_BINARY_DIR}/T42-DumpCPP/Debug )
    if ( CURR_DUMPCPP_EXECUTABLE )
        if ( ( NOT DUMPCPP_EXECUTABLE ) OR ( "${CURR_DUMPCPP_EXECUTABLE}" IS_NEWER_THAN "${DUMPCPP_EXECUTABLE}" ) )
            SET( DUMPCPP_EXECUTABLE ${CURR_DUMPCPP_EXECUTABLE} )
            SET( DUMPCPP_TYPE ${CURR_DUMPCPP_TYPE} )
        endif()
    endif()

    FindDumpCPPExec( CURR_DUMPCPP_EXECUTABLE CURR_DUMPCPP_TYPE ${QUIET} ${CMAKE_INSTALL_PREFIX} )
    if ( CURR_DUMPCPP_EXECUTABLE )
        if ( ( NOT DUMPCPP_EXECUTABLE ) OR ( "${CURR_DUMPCPP_EXECUTABLE}" IS_NEWER_THAN "${DUMPCPP_EXECUTABLE}" ) )
            SET( DUMPCPP_EXECUTABLE ${CURR_DUMPCPP_EXECUTABLE} )
            SET( DUMPCPP_TYPE ${CURR_DUMPCPP_TYPE} )
        endif()
    endif()

    if( ( NOT DUMPCPP_EXECUTABLE )
        OR ( NOT EXISTS "${DUMPCPP_EXECUTABLE}" ) 
        OR ( NOT IS_EXECUTABLE "${DUMPCPP_EXECUTABLE}") 
        )
        if ( NOT QUIET )
            MESSAGE( WARNING "Could not find dumpcpp.  Re-run cmake after initial build to pickup any local changes" )
            MESSAGE( CHECK_FAIL "failed" )
        endif()
        return()
    endif()

    if( "${DUMPCPP_TYPE}" STREQUAL "install" )
        if ( NOT QUIET )
            MESSAGE( WARNING "Could not find build area dumpcpp.  Re-run cmake after initial build to pickup any local changes" )
        endif()
    endif()

    file( REAL_PATH ${DUMPCPP_EXECUTABLE} DUMPCPP_EXECUTABLE EXPAND_TILDE)
    file( TO_CMAKE_PATH ${DUMPCPP_EXECUTABLE} DUMPCPP_EXECUTABLE)

    execute_process( COMMAND ${DUMPCPP_EXECUTABLE} --version OUTPUT_VARIABLE version OUTPUT_STRIP_TRAILING_WHITESPACE)
    SET( DUMPCPP_VERSION ${version} )
    
    if ( NOT QUIET )
        file( TIMESTAMP ${DUMPCPP_EXECUTABLE} TS)
        MESSAGE( CHECK_PASS "passed - ${DUMPCPP_EXECUTABLE} - ${DUMPCPP_VERSION} - ${DUMPCPP_TYPE} - ${TS}" )
    endif()
    
    set( ${EXEC_VAR} ${DUMPCPP_EXECUTABLE} PARENT_SCOPE)
    set( ${VERSION_VAR} ${DUMPCPP_VERSION} PARENT_SCOPE)
    set( ${DUMPCPP_TYPE_VAR} ${DUMPCPP_TYPE} PARENT_SCOPE)
endfunction()

function( BetterDumpCPPAvailable CURR_DUMP_TYPE RESULT )
    message( CHECK_START "Checking for Latest build of T42-DumpCPP" )

    FindDumpCPP( DUMPCPP_EXECUTABLE_CURR DUMPCPP_VERSION_CURR DUMPCPP_TYPE_CURR false )

    SET( ${RESULT} false PARENT_SCOPE )

    if ( NOT DUMPCPP_EXECUTABLE_CURR )
        message( STATUS "DUMPCPP_EXECUTABLE_CURR NOT FOUND" )
        MESSAGE( CHECK_FAIL "not found" )
        return()
    endif()
    
    SET( ${RESULT} true PARENT_SCOPE )
    MESSAGE( CHECK_PASS "${DUMPCPP_TYPE_CURR} build found" )
endfunction()

BetterDumpCPPAvailable( "${DUMPCPP_TYPE}" _BETTER_AVAIL )

if ( _BETTER_AVAIL )
    UNSET( DUMPCPP_EXECUTABLE CACHE )
    UNSET( DUMPCPP_VERSION CACHE )
    UNSET( DUMPCPP_TYPE CACHE )
    FindDumpCPP( DUMPCPP_EXECUTABLE DUMPCPP_VERSION DUMPCPP_TYPE true )
endif()    

FUNCTION(FileForTypeID typeID prefix )
    set( ${prefix}_TYPEID_FILEPATH FALSE)
    
    message( CHECK_START "Finding Library File For TypeID - ID=${typeID}" )
    
    string(CONCAT regPathBase "HKEY_LOCAL_MACHINE\\Software\\Classes\\TypeLib\\"  ${typeID} )
    #message( STATUS "regPathBase=${regPathBase}" )
    cmake_host_system_information(RESULT codes QUERY WINDOWS_REGISTRY ${regPathBase} SUBKEYS SEPARATOR ";")

    #MESSAGE( STATUS "codes=${codes}" )
    SET( FOUND FALSE )
    foreach( code ${codes} )
        if ( FOUND )
            break()
        endif()
        string(CONCAT regPathZero ${regPathBase} "\\" ${code} "\\0" )
        #MESSAGE( STATUS "regPathZero=${regPathZero}" )
        cmake_host_system_information(RESULT oses QUERY WINDOWS_REGISTRY ${regPathZero} SUBKEYS SEPARATOR ";")
        foreach( os ${oses} )
            string(CONCAT regPath ${regPathZero} "\\" ${os} )
            #MESSAGE( STATUS "regPath=${regPath}" )
            cmake_host_system_information(RESULT path QUERY WINDOWS_REGISTRY ${regPath} VALUE "" )
            #MESSAGE( STATUS "path=${path}" )
            if ( EXISTS ${path} )
                cmake_path( CONVERT ${path} TO_CMAKE_PATH_LIST _PATH NORMALIZE)
                #message( STATUS "${prefix}_TYPEID_FILEPATH = ${${prefix}_TYPEID_FILEPATH}" )
                set( ${prefix}_TYPEID_FILEPATH ${_PATH} PARENT_SCOPE )
                SET( FOUND TRUE )
                break()
            endif()
        endforeach()
    endforeach()
    
    if ( FOUND )
        MESSAGE( CHECK_PASS "passed - ${_PATH}" )
    else()
        MESSAGE( CHECK_FAIL "failed" )
    endif()
    
endfunction()


MACRO( GenerateCPPFromFileID fileID prefix enumPrefix )
    if (    ( NOT DUMPCPP_EXECUTABLE ) 
         OR ( NOT EXISTS ${DUMPCPP_EXECUTABLE} ) 
         OR ( NOT IS_EXECUTABLE ${DUMPCPP_EXECUTABLE} ) )
        message( FATAL_ERROR "${DUMPCPP_EXECUTABLE} does not exist or is not an executable" )
    endif()

    #message( STATUS "DUMPCPP_EXECUTABLE=${DUMPCPP_EXECUTABLE}" )
    FileForTypeID( ${fileID} ${prefix} )

    if ( NOT EXISTS ${${prefix}_TYPEID_FILEPATH} )
        message( FATAL_ERROR "Could not find OLB file '${${prefix}_TYPEID_FILEPATH}' for file id ${fileID}" )
    endif()

    set( ${prefix}_CPP ${CMAKE_CURRENT_BINARY_DIR}/${prefix}.cpp )
    set( ${prefix}_H ${CMAKE_CURRENT_BINARY_DIR}/${prefix}.h )

    #message( STATUS "${prefix}_CPP=${${prefix}_CPP}" )
    #message( STATUS "${prefix}_H=${${prefix}_H}" )
    #message( STATUS "DUMPCPP_EXECUTABLE=${DUMPCPP_EXECUTABLE} - ${DUMPCPP_VERSION}" )

    find_program( MOC_EXEC moc.exe REQUIRED )

    ADD_CUSTOM_COMMAND( 
        OUTPUT 
            ${${prefix}_CPP} ${${prefix}_H}
        COMMENT "[DUMPCPP] Generating ${prefix}.cpp and ${prefix}.h from '${${prefix}_TYPEID_FILEPATH}' using \"${DUMPCPP_EXECUTABLE} - ${DUMPCPP_VERSION}\""
        COMMAND echo ${CMAKE_COMMAND} -E env "PATH=${QT6_INSTALL_PREFIX}/bin;$ENV{PATH}" "${DUMPCPP_EXECUTABLE}" ${fileID} -o ${prefix} --enum_class --gen_tofrom_enum --prefix ${enumPrefix} --disable_clang_format --moc_exec "${MOC_EXEC}"
        COMMAND      ${CMAKE_COMMAND} -E env "PATH=${QT6_INSTALL_PREFIX}/bin;$ENV{PATH}" "${DUMPCPP_EXECUTABLE}" ${fileID} -o ${prefix} --enum_class --gen_tofrom_enum --prefix ${enumPrefix} --disable_clang_format --moc_exec "${MOC_EXEC}"
        VERBATIM
        DEPENDS
           ${${prefix}_TYPEID_FILEPATH}
           ${DUMPCPP_EXECUTABLE}
    )
endmacro()
   


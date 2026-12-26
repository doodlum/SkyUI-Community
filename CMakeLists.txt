cmake_minimum_required(VERSION 4.2)

include(Version.cmake)
project(SkyUI VERSION ${VER_MAJOR}.${VER_MINOR} LANGUAGES NONE)

option(ENABLE_FPS_PATCH "Patch eligible SWFs to 120 FPS" OFF)
option(SKYUI_INTERFACE_ONLY "Build only the SWF targets, without Skyrim or deployment" OFF)

if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE Debug CACHE STRING "Debug or Release" FORCE)
endif()
string(TOUPPER "${CMAKE_BUILD_TYPE}" build_type)
if(build_type STREQUAL "DEBUG")
    set(IS_DEBUG_BUILD TRUE)
elseif(build_type STREQUAL "RELEASE")
    set(IS_DEBUG_BUILD FALSE)
else()
    message(FATAL_ERROR "Unsupported build type '${CMAKE_BUILD_TYPE}'. Choose Debug or Release.")
endif()

list(APPEND CMAKE_MODULE_PATH
    "${PROJECT_SOURCE_DIR}/cmake"
    "${PROJECT_SOURCE_DIR}/external/BethesdaCMakeModules/Modules"
)

include(ImportToSWF)
add_custom_target(ActionScript ALL)
set(SWF_COMPILED_OUTPUTS "")
include(source/swfsources.cmake)

if(SKYUI_INTERFACE_ONLY)
    return()
endif()

if(NOT EXISTS "${PROJECT_SOURCE_DIR}/external/BethesdaCMakeModules/Modules/Papyrus.cmake")
    message(FATAL_ERROR "Missing BethesdaCMakeModules. Run git submodule update --init.")
endif()

include(BuildPaths)
if(NOT SkyrimSE_PATH)
    if(CMAKE_HOST_SYSTEM_NAME STREQUAL "Linux")
        set(steam "$ENV{HOME}/.local/share/Steam")
    else()
        set(steam "C:/Program Files (x86)/Steam")
    endif()
    set(SkyrimSE_PATH "${steam}/steamapps/common/Skyrim Special Edition" CACHE PATH
        "Path to Skyrim Special Edition installation" FORCE)
endif()

if(CMAKE_HOST_SYSTEM_NAME STREQUAL "Linux")
    include(LinuxTools)
else()
    set(_PAPYRUS_GAME_DIR "${SkyrimSE_PATH}")
    if(NOT EXISTS "${SkyrimSE_PATH}/Papyrus Compiler/PapyrusCompiler.exe")
        message(WARNING "PapyrusCompiler.exe is missing under '${SkyrimSE_PATH}/Papyrus Compiler'. "
            "Install the Creation Kit or use the swf preset to build only the interface.")
    endif()
    # Let the upstream modules reuse their downloads on reconfiguration.
    list(APPEND CMAKE_PROGRAM_PATH
        "${PROJECT_BINARY_DIR}/tools/AFKPexAnon"
        "${PROJECT_BINARY_DIR}/tools"
    )
endif()

# Upstream Papyrus_Add appends VERBATIM to an existing command.
block(SCOPE_FOR POLICIES)
    cmake_policy(SET CMP0175 OLD)
    include(Papyrus)
endblock()
file(GLOB PAPYRUS_SOURCES CONFIGURE_DEPENDS "${PROJECT_SOURCE_DIR}/source/scripts/*.psc")
file(MAKE_DIRECTORY "${PROJECT_BINARY_DIR}/_Papyrus")
Papyrus_Add(Papyrus
    GAME "${_PAPYRUS_GAME_DIR}"
    MODE SkyrimSE
    IMPORTS
        "${PROJECT_SOURCE_DIR}/source/scripts"
        "${SkyrimSE_PATH}/Data/Scripts/Source"
        "${SkyrimSE_PATH}/Data/Source/Scripts"
    SOURCES ${PAPYRUS_SOURCES}
    ANONYMIZE
    SKIP_DEFAULT_IMPORTS
)

# Both modes use the same set of assets. SWFs always come from the build tree.
set(data_dir "${PROJECT_SOURCE_DIR}/data")
set(esp "${data_dir}/SkyUI_SE.esp")
file(GLOB_RECURSE assets CONFIGURE_DEPENDS "${data_dir}/interface/*")
list(FILTER assets EXCLUDE REGEX "\\.swf$")
set(payload ${Papyrus_OUTPUT} ${SWF_COMPILED_OUTPUTS} ${assets})
set(manifest "${PROJECT_BINARY_DIR}/payload.txt")
set(deploy_script "${PROJECT_SOURCE_DIR}/cmake/Deploy.cmake")
list(JOIN payload "\n" contents)
file(CONFIGURE OUTPUT "${manifest}" CONTENT "@contents@\n" @ONLY)

if(IS_DEBUG_BUILD)
    if(NOT MOD_DEBUG_PATH)
        set(MOD_DEBUG_PATH "${PROJECT_SOURCE_DIR}/dist" CACHE PATH "Debug deployment directory" FORCE)
    endif()
    # Check the external destination even on a no-op build. MO2 files may have
    # been removed or replaced since the last deployment.
    add_custom_target(deploy_debug ALL
        COMMAND "${CMAKE_COMMAND}" "-DMANIFEST=${manifest}" "-DDATA_DIR=${data_dir}"
            "-DOUTPUT_DIR=${MOD_DEBUG_PATH}" "-DESP=${esp}" -P "${deploy_script}"
        DEPENDS "${esp}" ${assets}
        COMMENT "Deploying to ${MOD_DEBUG_PATH}"
        VERBATIM
    )
    add_dependencies(deploy_debug Papyrus ActionScript)
else()
    include(BSArchive)
    BSArchive_FindBSArch()
    set(bsa "${PROJECT_BINARY_DIR}/SkyUI_SE.bsa")
    set(zip "${PROJECT_SOURCE_DIR}/dist/SkyUI_SE-${PROJECT_VERSION}.zip")
    set(package_script "${PROJECT_SOURCE_DIR}/cmake/Package.cmake")

    # Stage in one process. A change to the manifest also invalidates the BSA
    # when files are removed, even if all remaining inputs are unchanged.
    add_custom_command(
        OUTPUT "${bsa}"
        COMMAND "${CMAKE_COMMAND}" "-DMANIFEST=${manifest}" "-DDATA_DIR=${data_dir}" -P "${deploy_script}"
        COMMAND "${BSARCH_COMMAND}" pack "${PROJECT_BINARY_DIR}/_BSArchive" "${bsa}" -sse -mt
        DEPENDS ${payload} "${manifest}" "${deploy_script}" "${BSARCH_COMMAND}"
        COMMENT "Packing SkyUI_SE.bsa"
        VERBATIM
    )
    add_custom_target(BSA DEPENDS "${bsa}")
    add_dependencies(BSA Papyrus ActionScript)

    add_custom_command(
        OUTPUT "${zip}"
        COMMAND "${CMAKE_COMMAND}" "-DBSA_FILE=${bsa}" "-DESP_FILE=${esp}"
            "-DZIP_OUTPUT=${zip}" -P "${package_script}"
        DEPENDS "${bsa}" "${esp}" "${package_script}"
        COMMENT "Packaging ${zip}"
        VERBATIM
    )
    add_custom_target(release ALL DEPENDS "${zip}")
    add_dependencies(release BSA)
endif()

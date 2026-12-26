# Older CMake caches can still point at the launchers formerly tracked by Git.
set(FFDEC_CLI "" CACHE FILEPATH "External FFDec launcher (empty to download the pinned CLI)")
set(FFDEC_JAVA_OPTIONS "-XX:TieredStopAtLevel=1" CACHE STRING "JVM options for FFDec (CMake list)")
if(FFDEC_CLI AND NOT FFDEC_CLI STREQUAL "${PROJECT_SOURCE_DIR}/tools/FFDec/ffdec-cli"
             AND NOT FFDEC_CLI STREQUAL "${PROJECT_SOURCE_DIR}/tools/FFDec/ffdec-cli.exe")
    set(_ffdec "${FFDEC_CLI}")
    set(_ffdec_files "${FFDEC_CLI}")
else()
    find_package(Java REQUIRED COMPONENTS Runtime)
    include(FFDec)
    prepare_ffdec(_ffdec_dir)
    set(_ffdec_files
        "${_ffdec_dir}/ffdec-cli.jar"
        "${_ffdec_dir}/ffdec.jar"
        "${_ffdec_dir}/lib/ffdec_lib.jar"
    )
    set(_ffdec "${Java_JAVA_EXECUTABLE}" ${FFDEC_JAVA_OPTIONS} -jar "${_ffdec_dir}/ffdec-cli.jar")
endif()
foreach(_tool IN LISTS _ffdec_files)
    if(NOT EXISTS "${_tool}")
        message(FATAL_ERROR "Missing FFDec dependency: ${_tool}")
    endif()
endforeach()

if(ENABLE_FPS_PATCH)
    find_package(Python3 REQUIRED COMPONENTS Interpreter)
endif()

set(_stage_dir "${PROJECT_BINARY_DIR}/_staging")

# add_swf(<path without extension> [DEBUG_ONLY] [NO_FPS_PATCH] [<class.as> ...])
function(add_swf name)
    cmake_parse_arguments(PARSE_ARGV 1 swf "DEBUG_ONLY;NO_FPS_PATCH" "" "")
    if(swf_DEBUG_ONLY AND NOT IS_DEBUG_BUILD)
        return()
    endif()

    string(REPLACE "/" "_" id "${name}")
    set(target "AS_${id}")
    set(xml "${PROJECT_SOURCE_DIR}/source/swf/${name}.xml")
    set(output "${PROJECT_BINARY_DIR}/interface/${name}.swf")
    if(NOT EXISTS "${xml}")
        message(FATAL_ERROR "${target}: missing XML source ${xml}")
    endif()

    if(ENABLE_FPS_PATCH AND NOT swf_NO_FPS_PATCH)
        set(patched "${_stage_dir}/xml/${name}.xml")
        set(patcher "${PROJECT_SOURCE_DIR}/tools/xml_fps_patcher.py")
        add_custom_command(
            OUTPUT "${patched}"
            COMMAND "${Python3_EXECUTABLE}" "${patcher}" --file "${xml}" --output "${patched}" --fps 120
            DEPENDS "${xml}" "${patcher}"
            COMMENT "Patching FPS for ${name}.xml"
            VERBATIM
        )
        set(xml "${patched}")
    endif()

    # Cache the XML conversion separately only if a second pass is needed.
    set(classes ${swf_UNPARSED_ARGUMENTS})
    if(classes)
        set(base "${PROJECT_BINARY_DIR}/interface/base/${name}.swf")
    else()
        set(base "${output}")
    endif()
    # Make does not track command changes. Invalidate this conversion when
    # switching the XML input, the FFDec command or the need for a base SWF.
    set(settings "${_stage_dir}/${target}.txt")
    file(CONFIGURE OUTPUT "${settings}" CONTENT "@_ffdec@\n@xml@\n@base@\n" @ONLY)
    cmake_path(GET base PARENT_PATH base_dir)
    add_custom_command(
        OUTPUT "${base}"
        COMMAND "${CMAKE_COMMAND}" -E make_directory "${base_dir}"
        COMMAND ${_ffdec} -xml2swf "${xml}" "${base}"
        DEPENDS "${xml}" "${settings}" ${_ffdec_files}
        COMMENT "Converting ${name}.xml"
        VERBATIM
    )

    set(sources "")
    if(classes)
        set(source_dir "${PROJECT_SOURCE_DIR}/source/actionscript")
        set(versioned "")
        set(classpaths "")
        foreach(src IN LISTS classes)
            # Strip the source group (Common/, Vanilla/, etc.) for FFDec.
            string(REGEX REPLACE "^[^/]+/" "" class "${src}")
            if(NOT src MATCHES "^[^/]+/.+\\.as$" OR NOT EXISTS "${source_dir}/${src}")
                message(FATAL_ERROR "${target}: invalid ActionScript source '${src}'")
            endif()
            if(class IN_LIST classpaths)
                message(FATAL_ERROR "${target}: duplicate class '${class}'")
            endif()
            list(APPEND classpaths "${class}")
            list(APPEND sources "${source_dir}/${src}")
            if(class IN_LIST VERSION_METADATA_TARGETS)
                list(APPEND versioned "${class}")
            endif()
        endforeach()

        set(stage_script "${CMAKE_CURRENT_FUNCTION_LIST_DIR}/StageActionScript.cmake")
        set(stage "${_stage_dir}/${target}")
        set(manifest "${stage}.cmake")
        set(version_dependency "")
        if(versioned)
            set(version_dependency "${PROJECT_SOURCE_DIR}/Version.cmake")
        endif()
        file(CONFIGURE OUTPUT "${manifest}" CONTENT [=[
set(classes "@classes@")
set(versioned "@versioned@")
]=] @ONLY)

        cmake_path(GET output PARENT_PATH output_dir)
        add_custom_command(
            OUTPUT "${output}"
            COMMAND "${CMAKE_COMMAND}" "-DSTAGE=${stage}" "-DSOURCE_DIR=${source_dir}"
                "-DOUTPUT_DIR=${output_dir}" -P "${stage_script}"
            COMMAND ${_ffdec} -config autoDeobfuscate=false,decompile=false -onerror abort
                -importScript "${base}" "${output}" "${stage}"
            DEPENDS "${base}" ${sources} "${manifest}" "${stage_script}" ${version_dependency} ${_ffdec_files}
            COMMENT "Importing ActionScript into ${name}.swf"
            VERBATIM
        )
    endif()

    add_custom_target("${target}" DEPENDS "${output}" SOURCES ${sources})
    add_dependencies(ActionScript "${target}")
    list(APPEND SWF_COMPILED_OUTPUTS "${output}")
    set(SWF_COMPILED_OUTPUTS "${SWF_COMPILED_OUTPUTS}" PARENT_SCOPE)
endfunction()

# All presets share one copy. Only a verified, fully extracted package is reusable.
function(prepare_ffdec result)
    set(tag "version26.7.0")
    set(package "ffdec_cli_26.7.0.zip")
    set(sha256 "f9ae9be3a88d821b18ba26eec6c552ddd1e6fbb7943b9af833379d1bcbdebc20")
    set(url "https://github.com/jindrapetrik/jpexs-decompiler/releases/download/${tag}/${package}")
    set(cache "${PROJECT_SOURCE_DIR}/build/tools/FFDec")
    set(dir "${cache}/${tag}")
    set(ready "${dir}/.ready-${sha256}")
    set(${result} "${dir}" PARENT_SCOPE)

    file(MAKE_DIRECTORY "${cache}")
    file(LOCK "${cache}/${tag}.lock" GUARD FUNCTION TIMEOUT 180)
    if(EXISTS "${ready}" AND EXISTS "${dir}/ffdec-cli.jar"
       AND EXISTS "${dir}/ffdec.jar" AND EXISTS "${dir}/lib/ffdec_lib.jar")
        return()
    endif()

    # EXPECTED_HASH also allows an offline build with a pre-downloaded ZIP.
    message(STATUS "Preparing FFDec CLI ${tag} from ${url}")
    file(DOWNLOAD "${url}" "${cache}/${package}"
        EXPECTED_HASH "SHA256=${sha256}" TLS_VERIFY ON TIMEOUT 120
    )
    file(REMOVE "${ready}")
    file(ARCHIVE_EXTRACT INPUT "${cache}/${package}" DESTINATION "${dir}" TOUCH)
    file(TOUCH "${ready}")
endfunction()

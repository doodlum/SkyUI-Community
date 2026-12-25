cmake_minimum_required(VERSION 4.2)

cmake_path(GET BSA_FILE PARENT_PATH build_dir)
cmake_path(GET ZIP_OUTPUT PARENT_PATH zip_dir)
cmake_path(GET BSA_FILE FILENAME bsa)
cmake_path(GET ESP_FILE FILENAME esp)
file(MAKE_DIRECTORY "${zip_dir}")
file(COPY_FILE "${ESP_FILE}" "${build_dir}/${esp}" ONLY_IF_DIFFERENT)

# Create the archive alongside its destination and publish only on success.
file(ARCHIVE_CREATE
    OUTPUT "${ZIP_OUTPUT}.tmp"
    WORKING_DIRECTORY "${build_dir}"
    PATHS "${bsa}" "${esp}"
    FORMAT zip
)
file(RENAME "${ZIP_OUTPUT}.tmp" "${ZIP_OUTPUT}")

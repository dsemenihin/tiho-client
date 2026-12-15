cmake_minimum_required(VERSION 3.13)
# C нужен для компиляции resources.c (GResource, генерируется glib-compile-resources).
project(runner LANGUAGES C CXX)

# Define the application target. To change its name, change BINARY_NAME in the
# top-level CMakeLists.txt, not the value here, or `flutter run` will no longer
# work.
#
# Иконка окна/таскбара встраивается в бинарник через GResource,
# чтобы не зависеть от внешних файлов при любом способе запуска.
find_program(GLIB_COMPILE_RESOURCES glib-compile-resources REQUIRED)
set(APP_RESOURCES_C "${CMAKE_CURRENT_BINARY_DIR}/resources.c")
add_custom_command(
  OUTPUT "${APP_RESOURCES_C}"
  COMMAND ${GLIB_COMPILE_RESOURCES}
          --sourcedir "${CMAKE_CURRENT_SOURCE_DIR}"
          --generate-source
          --target "${APP_RESOURCES_C}"
          "${CMAKE_CURRENT_SOURCE_DIR}/resources.gresource.xml"
  DEPENDS
    "${CMAKE_CURRENT_SOURCE_DIR}/resources.gresource.xml"
    "${CMAKE_CURRENT_SOURCE_DIR}/icons/app_icon.png"
  VERBATIM
)
# Сгенерированный код не должен ломать сборку из-за -Wall -Werror.
set_source_files_properties("${APP_RESOURCES_C}" PROPERTIES COMPILE_OPTIONS "-w")

# Any new source files that you add to the application should be added here.
add_executable(${BINARY_NAME}
  "main.cc"
  "my_application.cc"
  "${APP_RESOURCES_C}"
  "${FLUTTER_MANAGED_DIR}/generated_plugin_registrant.cc"
)

# Apply the standard set of build settings. This can be removed for applications
# that need different build settings.
apply_standard_settings(${BINARY_NAME})

# Add preprocessor definitions for the application ID.
add_definitions(-DAPPLICATION_ID="${APPLICATION_ID}")

# Add dependency libraries. Add any application-specific dependencies here.
target_link_libraries(${BINARY_NAME} PRIVATE flutter)
target_link_libraries(${BINARY_NAME} PRIVATE PkgConfig::GTK)

target_include_directories(${BINARY_NAME} PRIVATE "${CMAKE_SOURCE_DIR}")

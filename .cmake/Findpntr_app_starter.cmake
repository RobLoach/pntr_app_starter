find_package(pntr REQUIRED)
find_package(pntr_app REQUIRED)

list(APPEND LIBRARIES
    pntr
    pntr_app
)

list(TRANSFORM SOURCES PREPEND ${PROJECT_SOURCE_DIR}/)

# Use the project name as the application title
add_compile_definitions(APP_NAME="${PROJECT_NAME}")

# Resources: copied next to the executables on every build, so edits show up without reconfiguring
if (EXISTS ${PROJECT_SOURCE_DIR}/resources)
    file(GLOB_RECURSE RESOURCES CONFIGURE_DEPENDS ${PROJECT_SOURCE_DIR}/resources/*)
    add_custom_target(${PROJECT_NAME}_resources ALL
        COMMAND ${CMAKE_COMMAND} -E copy_directory ${PROJECT_SOURCE_DIR}/resources ${CMAKE_CURRENT_BINARY_DIR}/resources
    )
    set(EMSCRIPTEN_RESOURCES --preload-file ${PROJECT_SOURCE_DIR}/resources@/resources)
else()
    set(EMSCRIPTEN_RESOURCES)
    set(RESOURCES)
endif()

# Emscripten builds a single index.html: the Web target, or raylib when WEB is off.
if (RAYLIB AND (NOT EMSCRIPTEN OR NOT WEB))
    find_package(raylib QUIET)
    set(project_name_raylib ${PROJECT_NAME}_raylib)

    add_executable(${project_name_raylib}
        ${SOURCES}
    )

    target_link_libraries(${project_name_raylib} PUBLIC
        raylib_static
        ${LIBRARIES}
    )

    # Platform Updates
    if (EMSCRIPTEN)
        set_target_properties(${project_name_raylib} PROPERTIES OUTPUT_NAME "index")
        set_target_properties(${project_name_raylib} PROPERTIES SUFFIX ".html")
        set_property(TARGET ${project_name_raylib} APPEND PROPERTY LINK_DEPENDS ${RESOURCES})
        target_link_options(${project_name_raylib} PUBLIC
            -sASSERTIONS=1
            -sWASM=1
            -sASYNCIFY
            ${EMSCRIPTEN_RESOURCES}
            --shell-file ${CMAKE_CURRENT_LIST_DIR}/shell.html
        )
    else()
        set_property(TARGET ${project_name_raylib} PROPERTY C_STANDARD 11)
    endif()

    if (APPLE AND NOT EMSCRIPTEN)
        target_link_libraries(${project_name_raylib} PUBLIC "-framework IOKit")
        target_link_libraries(${project_name_raylib} PUBLIC "-framework Cocoa")
        target_link_libraries(${project_name_raylib} PUBLIC "-framework OpenGL")
    endif()

    target_compile_definitions(${project_name_raylib} PUBLIC
        PNTR_APP_RAYLIB
    )
endif()

if (RGFW AND NOT EMSCRIPTEN)
    find_package(rgfw REQUIRED)
    set(project_name_rgfw ${PROJECT_NAME}_rgfw)

    add_executable(${project_name_rgfw}
        ${SOURCES}
    )
    target_compile_definitions(${project_name_rgfw} PUBLIC
        PNTR_APP_RGFW
    )
    target_include_directories(${project_name_rgfw} PUBLIC
        ${rgfw_SOURCE_DIR}
    )
    target_link_libraries(${project_name_rgfw} PUBLIC
        ${LIBRARIES}
    )
    if (APPLE)
        target_link_libraries(${project_name_rgfw} PUBLIC "-framework CoreVideo" "-framework Cocoa" "-framework IOKit")
    elseif (WIN32)
        target_link_libraries(${project_name_rgfw} PUBLIC gdi32)
    else()
        target_link_libraries(${project_name_rgfw} PUBLIC X11 Xrandr ${CMAKE_DL_LIBS} m)
    endif()
    set_property(TARGET ${project_name_rgfw} PROPERTY C_STANDARD 11)
endif()

# The CLI uses termbox2, which needs POSIX terminal headers that Windows lacks.
if (CLI AND NOT EMSCRIPTEN AND NOT WIN32)
    set(project_name_cli ${PROJECT_NAME}_cli)

    add_executable(${project_name_cli}
        ${SOURCES}
    )
    target_compile_definitions(${project_name_cli} PUBLIC
        PNTR_APP_CLI
    )
    target_link_libraries(${project_name_cli} PUBLIC
        ${LIBRARIES}
    )
    set_property(TARGET ${project_name_cli} PROPERTY C_STANDARD 11)
endif()

if (SDL AND NOT EMSCRIPTEN)
    set(project_name_sdl ${PROJECT_NAME}_sdl)
    add_executable(${project_name_sdl}
        ${SOURCES}
    )

    target_compile_definitions(${project_name_sdl} PUBLIC
        PNTR_APP_SDL
    )

    # SDL
    set(SDL_SHARED FALSE)
    set(SDL_STATIC TRUE)
    set(SDL_TEST_LIBRARY FALSE)
    set(SDL_TESTS FALSE)
    set(SDL_INSTALL FALSE)
    find_package(SDL3 REQUIRED)

    # SDL_mixer
    set(SDLMIXER_BUILD_SHARED_LIBS OFF)
    set(SDLMIXER_VORBIS STB)
    set(SDLMIXER_INSTALL OFF)
    set(SDLMIXER_DEPS_SHARED OFF)
    set(SDLMIXER_VENDORED OFF)
    set(SDLMIXER_SAMPLES OFF)
    set(SDLMIXER_SAMPLES_INSTALL OFF)
    set(SDLMIXER_CMD OFF)
    set(SDLMIXER_FLAC OFF)
    set(SDLMIXER_FLAC_DRFLAC OFF)
    set(SDLMIXER_FLAC_LIBFLAC OFF)
    set(SDLMIXER_MOD OFF)
    set(SDLMIXER_MOD_XMP OFF)
    set(SDLMIXER_MOD_MODPLUG OFF)
    set(SDLMIXER_MP3 OFF)
    set(SDLMIXER_MP3_MPG123 OFF)
    set(SDLMIXER_MP3_DRMP3 OFF)
    set(SDLMIXER_MIDI_NATIVE OFF)
    set(SDLMIXER_MIDI_FLUIDSYNTH OFF)
    set(SDLMIXER_OPUS OFF)
    set(SDLMIXER_OPUS_SHARED OFF)
    set(SDLMIXER_VORBIS_VORBISFILE OFF)
    set(SDLMIXER_WAVPACK OFF)
    find_package(SDL3_mixer REQUIRED)

    target_link_libraries(${project_name_sdl} PUBLIC
        ${LIBRARIES}
        SDL3::SDL3
        SDL3_mixer::SDL3_mixer-static
    )
    set_property(TARGET ${project_name_sdl} PROPERTY C_STANDARD 11)
endif()

if (LIBRETRO AND NOT EMSCRIPTEN)
    find_package(libretrocommon REQUIRED)
    find_package(libretrodeps REQUIRED)
    set(project_name_libretro ${PROJECT_NAME}_libretro)

    add_library(${project_name_libretro} SHARED
        ${SOURCES}
        ${libretrocommon_SOURCE_DIR}/audio/audio_mix.c
        ${libretrocommon_SOURCE_DIR}/audio/audio_mixer.c
        ${libretrocommon_SOURCE_DIR}/audio/conversion/float_to_s16.c
        ${libretrocommon_SOURCE_DIR}/audio/conversion/float_to_s16_neon.c
        ${libretrocommon_SOURCE_DIR}/audio/conversion/mono_to_stereo_float.c
        ${libretrocommon_SOURCE_DIR}/audio/conversion/s16_to_float.c
        ${libretrocommon_SOURCE_DIR}/audio/conversion/s16_to_float_neon.c
        ${libretrocommon_SOURCE_DIR}/audio/conversion/stereo_to_mono_float.c
        ${libretrocommon_SOURCE_DIR}/audio/resampler/audio_resampler.c
        ${libretrocommon_SOURCE_DIR}/audio/resampler/audio_resampler_int16.c
        ${libretrocommon_SOURCE_DIR}/audio/resampler/drivers/nearest_resampler.c
        ${libretrocommon_SOURCE_DIR}/audio/resampler/drivers/nearest_resampler_int16.c
        ${libretrocommon_SOURCE_DIR}/audio/resampler/drivers/sinc_resampler.c
        ${libretrocommon_SOURCE_DIR}/audio/resampler/drivers/sinc_resampler_int16.c
        ${libretrocommon_SOURCE_DIR}/compat/compat_posix_string.c
        ${libretrocommon_SOURCE_DIR}/compat/compat_snprintf.c
        ${libretrocommon_SOURCE_DIR}/compat/compat_strcasestr.c
        ${libretrocommon_SOURCE_DIR}/compat/compat_strl.c
        ${libretrocommon_SOURCE_DIR}/compat/fopen_utf8.c
        ${libretrocommon_SOURCE_DIR}/encodings/encoding_utf.c
        ${libretrocommon_SOURCE_DIR}/features/features_cpu.c
        ${libretrocommon_SOURCE_DIR}/file/config_file.c
        ${libretrocommon_SOURCE_DIR}/file/config_file_userdata.c
        ${libretrocommon_SOURCE_DIR}/file/file_path.c
        ${libretrocommon_SOURCE_DIR}/file/file_path_io.c
        ${libretrocommon_SOURCE_DIR}/formats/audio_transfer.c
        ${libretrocommon_SOURCE_DIR}/formats/wav/rwav.c
        ${libretrocommon_SOURCE_DIR}/lists/string_list.c
        ${libretrocommon_SOURCE_DIR}/memmap/memalign.c
        ${libretrocommon_SOURCE_DIR}/streams/file_stream.c
        ${libretrocommon_SOURCE_DIR}/streams/file_stream_transforms.c
        ${libretrocommon_SOURCE_DIR}/streams/memory_stream.c
        ${libretrocommon_SOURCE_DIR}/string/rstrtod.c
        ${libretrocommon_SOURCE_DIR}/string/stdstring.c
        ${libretrocommon_SOURCE_DIR}/time/rtime.c
        ${libretrocommon_SOURCE_DIR}/vfs/vfs_implementation.c
    )
    target_include_directories(${project_name_libretro} PUBLIC
        ${libretrocommon_SOURCE_DIR}/include
        ${libretrodeps_SOURCE_DIR}
    )
    target_compile_definitions(${project_name_libretro} PUBLIC
        PNTR_APP_LIBRETRO
        __LIBRETRO__
        PATH_MAX=1024
        HAVE_RWAV=1
        HAVE_STB_VORBIS
    )
    target_link_libraries(${project_name_libretro} PUBLIC
        ${LIBRARIES}
    )
    set_target_properties(${project_name_libretro} PROPERTIES
        PREFIX ""
        POSITION_INDEPENDENT_CODE ON
    )
    set_property(TARGET ${project_name_libretro} PROPERTY C_STANDARD 11)
endif()

# Emscripten
if (WEB AND EMSCRIPTEN)
    set(project_name_web ${PROJECT_NAME}_web)

    add_executable(${project_name_web}
        ${SOURCES}
    )
    target_compile_definitions(${project_name_web} PUBLIC
        PNTR_APP_WEB
    )
    target_link_libraries(${project_name_web} PUBLIC
        ${LIBRARIES}
    )
    set_target_properties(${project_name_web} PROPERTIES SUFFIX ".html")
    set_target_properties(${project_name_web} PROPERTIES OUTPUT_NAME "index")
    set_property(TARGET ${project_name_web} APPEND PROPERTY LINK_DEPENDS ${RESOURCES})
    set_property(TARGET ${project_name_web} PROPERTY C_STANDARD 11)
    if (NOT CMAKE_BUILD_TYPE)
        set(CMAKE_BUILD_TYPE "Release")
    endif()

    target_link_options(${project_name_web} PUBLIC
        -sWASM=1
        ${EMSCRIPTEN_RESOURCES}
        --shell-file ${CMAKE_CURRENT_LIST_DIR}/shell.html
    )
endif()

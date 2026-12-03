# SDL3_mixer
include(FetchContent)
FetchContent_Declare(
    SDL3_mixerSource
    URL https://github.com/libsdl-org/SDL_mixer/archive/refs/tags/release-3.2.6.zip
    DOWNLOAD_EXTRACT_TIMESTAMP TRUE
)
FetchContent_MakeAvailable(SDL3_mixerSource)

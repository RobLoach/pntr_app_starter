# SDL3
include(FetchContent)
FetchContent_Declare(
    SDL3Source
    URL https://github.com/libsdl-org/SDL/archive/refs/tags/release-3.4.22.zip
    DOWNLOAD_EXTRACT_TIMESTAMP TRUE
)
FetchContent_MakeAvailable(SDL3Source)

# libretro-common
include(FetchContent)
FetchContent_Declare(
    libretrocommon
    URL https://github.com/libretro/libretro-common/archive/a3194c18ba65ef89734e1898a2f61403c255d368.zip
    DOWNLOAD_EXTRACT_TIMESTAMP TRUE
)
FetchContent_MakeAvailable(libretrocommon)

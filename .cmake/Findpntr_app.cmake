# pntr_app
include(FetchContent)
FetchContent_Declare(
    pntr_app
    URL https://github.com/RobLoach/pntr_app/archive/96b37dcafb108e9915610d8366b075c317d63492.zip
    DOWNLOAD_EXTRACT_TIMESTAMP TRUE
)
FetchContent_MakeAvailable(pntr_app)

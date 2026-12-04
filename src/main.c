#define PNTR_APP_IMPLEMENTATION
#define PNTR_ENABLE_DEFAULT_FONT
#include "pntr_app.h"

#ifndef APP_NAME
#define APP_NAME "pntr_app_starter"
#endif

typedef struct AppData {
    pntr_font* font;
    pntr_image* logo;
    int logoX; // Offset of the logo from the center of the screen
    int logoY;
} AppData;

bool Init(pntr_app* app) {
    AppData* appData = pntr_load_memory(sizeof(AppData));
    pntr_app_set_userdata(app, appData);

    // Load the default font
    appData->font = pntr_load_font_default();
    appData->logo = pntr_load_image("resources/logo.png");
    appData->logoX = 0;
    appData->logoY = 0;

    return true;
}

bool Update(pntr_app* app, pntr_image* screen) {
    AppData* appData = (AppData*)pntr_app_userdata(app);

    // Move the logo while the arrow keys or the gamepad D-pad are held down
    if (pntr_app_key_down(app, PNTR_APP_KEY_LEFT) || pntr_app_gamepad_button_down(app, -1, PNTR_APP_GAMEPAD_BUTTON_LEFT)) {
        appData->logoX -= 2;
    }
    if (pntr_app_key_down(app, PNTR_APP_KEY_RIGHT) || pntr_app_gamepad_button_down(app, -1, PNTR_APP_GAMEPAD_BUTTON_RIGHT)) {
        appData->logoX += 2;
    }
    if (pntr_app_key_down(app, PNTR_APP_KEY_UP) || pntr_app_gamepad_button_down(app, -1, PNTR_APP_GAMEPAD_BUTTON_UP)) {
        appData->logoY -= 2;
    }
    if (pntr_app_key_down(app, PNTR_APP_KEY_DOWN) || pntr_app_gamepad_button_down(app, -1, PNTR_APP_GAMEPAD_BUTTON_DOWN)) {
        appData->logoY += 2;
    }

    // Clear the background
    pntr_clear_background(screen, PNTR_RAYWHITE);

    // Draw the logo
    if (appData->logo) {
        pntr_draw_image(screen, appData->logo, screen->width / 2 - appData->logo->width / 2 + appData->logoX, screen->height / 2 - appData->logo->height / 2 + appData->logoY);
    }

    // Draw text on the screen
    pntr_draw_text(screen, appData->font, "Congrats! You created your first pntr_app!", 35, screen->height - 30, PNTR_DARKGRAY);

    return true;
}

void Close(pntr_app* app) {
    AppData* appData = (AppData*)pntr_app_userdata(app);

    // Unload the assets.
    pntr_unload_font(appData->font);
    pntr_unload_image(appData->logo);

    pntr_unload_memory(appData);
}

void Event(pntr_app* app, pntr_app_event* event) {
    AppData* appData = (AppData*)pntr_app_userdata(app);

    // Move the logo back to the center with Space, a mouse click, or the gamepad A button
    switch (event->type) {
        case PNTR_APP_EVENTTYPE_KEY_DOWN:
            if (event->key == PNTR_APP_KEY_SPACE) {
                appData->logoX = appData->logoY = 0;
            }
            break;
        case PNTR_APP_EVENTTYPE_MOUSE_BUTTON_DOWN:
            appData->logoX = appData->logoY = 0;
            break;
        case PNTR_APP_EVENTTYPE_GAMEPAD_BUTTON_DOWN:
            if (event->gamepadButton == PNTR_APP_GAMEPAD_BUTTON_A) {
                appData->logoX = appData->logoY = 0;
            }
            break;
        default:
            break;
    }
}

pntr_app Main(int argc, char* argv[]) {
    return (pntr_app) {
        .width = 400,
        .height = 225,
        .title = APP_NAME,
        .init = Init,
        .update = Update,
        .close = Close,
        .event = Event,
        .fps = 60
    };
}

package main

import "core:os"

import clayUi "clayUi"
import config "config"
import "core:fmt"
import "core:strings"
import engine "engine"
import rl "vendor:raylib"


main :: proc() {

	appState := &engine.appState {
		currentWindowHeight = DEFAULT_WINDOW_HEIGHT,
		currentWindowWidth = DEFAULT_WIDNOW_WIDTH,
	}


	rl.SetConfigFlags({.WINDOW_RESIZABLE})


	when ODIN_DISABLE_ASSERT {
		rl.SetTraceLogLevel(rl.TraceLogLevel.NONE)
	}

	rl.InitWindow(
		appState.currentWindowWidth,
		appState.currentWindowHeight,
		strings.clone_to_cstring(APP_NAME, context.temp_allocator),
	)
	defer rl.CloseWindow()

	config.checkAndSetOsConfig()


	appState.font = rl.LoadFontEx(
		strings.clone_to_cstring(DEFAULT_FONT_FILENAME, context.temp_allocator),
		96,
		nil,
		0,
	)


	clayUi.initClay(appState)
	//for testing the file buffer (should make it dynamic)

	fb, err := engine.loadFileAndIndex("main.odin")

	if err != nil {
		fmt.panicf("Cannot open the file main.odin")
	}

	append(&appState.fileBuffers, fb)


	rl.SetTargetFPS(144)
	for !rl.WindowShouldClose() {

		appState.currentWindowHeight = rl.GetScreenHeight()
		appState.currentWindowWidth = rl.GetScreenWidth()

		clayUi.setLayOutDimentionClay(
			f32(appState.currentWindowWidth),
			f32(appState.currentWindowHeight),
		)

		mousePointerPosition := rl.GetMousePosition()


		appState.deltaTime = rl.GetFrameTime()


		appState.uiRenderCommands = clayUi.createClayUiLayout(appState)

		rl.SetTextureFilter(appState.font.texture, rl.TextureFilter.BILINEAR)
		rl.BeginDrawing()
		clayUi.renderClayUi(appState, rl.GetMouseWheelMove(), rl.GetMousePosition())
		rl.EndDrawing()
		free_all(context.temp_allocator)
	}

	rl.UnloadFont(appState.font)


}


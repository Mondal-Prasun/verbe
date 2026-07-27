package main

import clayUi "clayUi"
import config "config"
import "core:fmt"
import "core:strings"
import rl "vendor:raylib"

WINDOW_HEIGHT: i32 : 900
WINDOW_WIDTH: i32 : 1400

GLOBAL_FONT: rl.Font


main :: proc() {


	rl.SetConfigFlags({.WINDOW_RESIZABLE})
	rl.InitWindow(WINDOW_WIDTH, WINDOW_HEIGHT, "Verbe")
	defer rl.CloseWindow()

	config.checkAndSetOsConfig()

	clayUi.initClay(f32(WINDOW_WIDTH), f32(WINDOW_HEIGHT))


	GLOBAL_FONT = rl.LoadFontEx("fonts/GoogleSansCode-Medium.ttf", 96, nil, 0)


	bufferTextPos: rl.Vector2
	textCaretPos: rl.Vector2

	mouseScrollStartPos: rl.Vector2 = {0, 0}
	isMouseSrolling: bool = false


	bufferText := strings.builder_make()

	rl.SetTargetFPS(144)
	for !rl.WindowShouldClose() {

		clayUi.setLayOutDimentionClay()

		mousePointerPosition := rl.GetMousePosition()


		if rl.IsMouseButtonPressed(rl.MouseButton.LEFT) {
			bufferTextPos = mousePointerPosition
			textCaretPos = {mousePointerPosition.x, mousePointerPosition.y + 5}
			fmt.printfln("buffer  current Text position  %f", bufferTextPos.x)
		}


		keyPressed := rl.GetKeyPressed()

		if keyPressed != rl.KeyboardKey.KEY_NULL {
			keyName := string(rl.GetKeyName(keyPressed))


			fmt.printfln("textCarret pos : %f", textCaretPos.x)


			if keyPressed == rl.KeyboardKey.SPACE {

				strings.write_string(&bufferText, " ")

			} else if keyPressed == rl.KeyboardKey.BACKSPACE {

				_, _ = strings.pop_rune(&bufferText)

			} else if keyPressed == rl.KeyboardKey.ENTER {

				strings.write_string(&bufferText, "\n")


			} else {

				strings.write_string(&bufferText, keyName)

			}


			bufferTextDimentions := rl.MeasureTextEx(
				GLOBAL_FONT,
				strings.to_cstring(&bufferText),
				20,
				1,
			)
			textCaretPos.x = bufferTextPos.x + bufferTextDimentions.x
		}


		rl.SetTextureFilter(GLOBAL_FONT.texture, rl.TextureFilter.BILINEAR)

		rl.BeginDrawing()
		deltaTime := rl.GetFrameTime()

		clayUi.renderClayUi(deltaTime, GLOBAL_FONT, rl.GetMouseWheelMove(), rl.GetMousePosition())


		rl.EndDrawing()
	}

	rl.UnloadFont(GLOBAL_FONT)


}


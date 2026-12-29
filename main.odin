package main

import "core:fmt"
import "core:os"
import rl "vendor:raylib"


WINDOW_HEIGHT: i32 : 600
WINDOW_WIDTH: i32 : 800
WINDOW_NAME: cstring : "Verbe"

smallBox :: struct {
	size: rl.Vector2,
	pos:  rl.Vector2,
}


main :: proc() {

	textSize: f32 = 25
	textSpacing: f32 = 1.2
	textColor: rl.Color = rl.WHITE

	glyphSizeMap := make(map[rune]rl.Vector2)


	fileByte, err := os.read_entire_file_from_path(
		"./main.odin",
		allocator = context.temp_allocator,
	)

	if err != nil {
		fmt.panicf("Cannot read file: main.odin : %v", err)
	}


	rl.InitWindow(WINDOW_WIDTH, WINDOW_HEIGHT, WINDOW_NAME)

	rl.SetWindowState({.WINDOW_RESIZABLE})

	font := rl.LoadFontEx("./fonts/GoogleSansCode-Medium.ttf", i32(textSize), nil, 0)

	rl.SetTextureFilter(font.texture, .BILINEAR)

	getAsciiGyphMeasure(&glyphSizeMap, font, textSize, textSpacing)

	fmt.printfln("Lenght of glyphMap :%v", len(glyphSizeMap))

	currentWindowWidth: i32 = WINDOW_WIDTH
	currentWindowHeight: i32 = WINDOW_HEIGHT


	for !rl.WindowShouldClose() {
		rl.BeginDrawing()

		rl.ClearBackground(rl.BLACK)
		currentWindowHeight = rl.GetScreenHeight()
		currentWindowWidth = rl.GetScreenWidth()


		glyphPosX: i32 = 0
		glyphPosY: i32 = 0
		n: i32 = 0
		m: i32 = 0


		for e in fileByte {

			char := rune(e)

			charSize, ok := glyphSizeMap[char]
			if (!ok) {
				// fmt.printf("Dont know rune: %v and byte is: %v\n", char, e)
			}

			switch char {
			case '\r':
				continue
			case '\n':
				m += 1
				glyphPosY = i32(charSize.y) * m
				n = 0
				continue
			}

			glyphPosX = i32(charSize.x) * n
			n += 1

			if (glyphPosX >= currentWindowWidth) {
				m += 1
				n = 0
				glyphPosY = i32(charSize.y) * m
			}

			rl.DrawTextEx(
				font,
				fmt.ctprint(char),
				{f32(glyphPosX), f32(glyphPosY)},
				textSize,
				textSpacing,
				rl.WHITE,
			)
			// rl.DrawRectangleLines(glyphPosX, glyphPosY, i32(charSize.x), i32(charSize.y), rl.RED)
		}

		rl.EndDrawing()
	}
}


getAsciiGyphMeasure :: proc(
	sizeMap: ^map[rune]rl.Vector2,
	font: rl.Font,
	textSize: f32,
	textSpacing: f32,
) {


	tabSpaces: f32 = 4 //This is for "tab" which is uassaly 4 spaces

	for e in 32 ..= 126 {

		char := fmt.ctprint(rune(e))
		size := rl.MeasureTextEx(font, char, textSize, textSpacing)

		sizeMap[rune(e)] = size
	}

	spaceSize := sizeMap[' ']

	sizeMap['\t'] = rl.Vector2{spaceSize.x * tabSpaces, spaceSize.y}
	sizeMap['\n'] = sizeMap['A']

}

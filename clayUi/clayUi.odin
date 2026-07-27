package clayUi

import clay "clay-odin"
import rl "vendor:raylib"


clayErrorHandeler :: proc "c" (errorData: clay.ErrorData) {}

clayMesureText :: proc "c" (
	text: clay.StringSlice,
	config: ^clay.TextElementConfig,
	userData: rawptr,
) -> clay.Dimensions {
	return {width = f32(text.length * i32(config.fontSize)), height = f32(config.fontSize)}
}

initClay :: proc(windowWidth: f32, windowHeight: f32) {
	minMemorySize := clay.MinMemorySize()

	memory := make([^]u8, minMemorySize)

	arena: clay.Arena = clay.CreateArenaWithCapacityAndMemory(uint(minMemorySize), memory)


	clay.Initialize(
		arena,
		{width = windowWidth, height = windowHeight},
		{handler = clayErrorHandeler},
	)

	clay.SetMeasureTextFunction(clayMesureText, nil)


}


setLayOutDimentionClay :: proc() {

	currentWidth := f32(rl.GetScreenWidth())
	currentHeight := f32(rl.GetScreenHeight())

	clay.SetLayoutDimensions(clay.Dimensions{width = currentWidth, height = currentHeight})
}


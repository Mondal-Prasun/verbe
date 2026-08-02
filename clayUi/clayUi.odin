package clayUi

import engine "../engine"
import "base:runtime"
import clay "clay-odin"
import "core:crypto/_fiat/field_curve448"
import "core:strings"
import rl "vendor:raylib"


clayErrorHandeler :: proc "c" (errorData: clay.ErrorData) {

	// context = runtime.default_context()

	// fmt.printfln(
	// 	"Clay ui error : %s",
	// 	// string(errorData.errorText.chars[:errorData.errorText.length]),
	// )
}

clayMesureText :: proc "c" (
	text: clay.StringSlice,
	config: ^clay.TextElementConfig,
	userData: rawptr,
) -> clay.Dimensions {

	context = runtime.default_context()

	if text.length == 0 {
		return {0, f32(config.fontSize)}
	}

	str := string(text.chars[:text.length])
	cstr := strings.clone_to_cstring(str, context.temp_allocator)

	font := (^rl.Font)(userData)

	textSize := rl.MeasureTextEx(font^, cstr, f32(config.fontSize), f32(config.letterSpacing))

	return clay.Dimensions{width = textSize.x, height = textSize.y}

}


initClay :: proc(appState: ^engine.appState) {
	minMemorySize := clay.MinMemorySize()

	memory := make([^]u8, minMemorySize * 10)

	arena: clay.Arena = clay.CreateArenaWithCapacityAndMemory(uint(minMemorySize), memory)


	clay.Initialize(
		arena,
		{width = f32(appState.currentWindowWidth), height = f32(appState.currentWindowHeight)},
		{handler = clayErrorHandeler},
	)

	clay.SetMeasureTextFunction(clayMesureText, &appState.font)


}


setLayOutDimentionClay :: proc(currentWidth: f32, currentHeight: f32) {
	clay.SetLayoutDimensions(clay.Dimensions{width = currentWidth, height = currentHeight})
}


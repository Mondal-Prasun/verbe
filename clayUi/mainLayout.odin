package clayUi

import engine "../engine"
import clay "clay-odin"
import "core:fmt"
import "core:strings"
import rl "vendor:raylib"

clayToRaylibColor :: proc(color: clay.Color) -> rl.Color {
	return rl.Color{u8(color.r), u8(color.g), u8(color.b), u8(color.a)}
}

clayStringSlieceToCstring :: proc(stringSlice: clay.StringSlice) -> cstring {

	wholeString := string(stringSlice.chars[:stringSlice.length])

	return strings.clone_to_cstring(wholeString, context.temp_allocator)

}


renderClayUi :: proc(appState: ^engine.appState, mouseWheelDelta: f32, mousePointerPos: [2]f32) {


	clay.SetPointerState(mousePointerPos, false)
	clay.UpdateScrollContainers(true, {0, mouseWheelDelta * 10}, appState.deltaTime)

	renderCommands := &appState.uiRenderCommands

	for i in 0 ..< i32(renderCommands.length) {

		renderCommand := clay.RenderCommandArray_Get(renderCommands, i)

		#partial switch renderCommand.commandType {
		case .Rectangle:
			rl.DrawRectangle(
				i32(renderCommand.boundingBox.x),
				i32(renderCommand.boundingBox.y),
				i32(renderCommand.boundingBox.width),
				i32(renderCommand.boundingBox.height),
				clayToRaylibColor(renderCommand.renderData.rectangle.backgroundColor),
			)
			break
		case .Text:
			rl.DrawTextEx(
				appState.font,
				clayStringSlieceToCstring(renderCommand.renderData.text.stringContents),
				{renderCommand.boundingBox.x, renderCommand.boundingBox.y},
				f32(renderCommand.renderData.text.fontSize),
				f32(renderCommand.renderData.text.letterSpacing),
				clayToRaylibColor(renderCommand.renderData.text.textColor),
			)
			break
		}

	}

}


createClayUiLayout :: proc(appState: ^engine.appState) -> clay.ClayArray(clay.RenderCommand) {
	clay.BeginLayout()

	if clay.UI()(
	{
		layout = {
			sizing = {width = clay.SizingGrow({}), height = clay.SizingGrow()},
			layoutDirection = .LeftToRight,
			padding = {left = 20, right = 15, top = 0, bottom = 15},
		},
		backgroundColor = {0, 0, 0, 255},
		clip = {vertical = true, childOffset = clay.GetScrollOffset()},
	},
	) {

		if clay.UI()({layout = {layoutDirection = .TopToBottom}}) {

			fb := appState.fileBuffers[len(appState.fileBuffers) - 1]

			lineCount := len(fb.newLineOffsetList)

			// fmt.println(fb.filePath)

			for i in 0 ..< lineCount {
				regularLineNumberUi(i, engine.getLineString(fb, i))
			}
		}
	}

	return clay.EndLayout(appState.deltaTime)
}

regularLineNumberUi :: proc(index: int, lineText: string) {

	str := fmt.tprint(index)
	if clay.UI()(
	{
		layout = {
			childGap = 16,
			sizing = {width = clay.SizingGrow({}), height = clay.SizingFixed(30)},
			// childAlignment = {.Left, .Center},
			layoutDirection = .LeftToRight,
		},
	},
	) {
		clay.Text(str, clay.TextElementConfig{fontSize = 22, textColor = {255, 255, 255, 255}})
		clay.Text(
			lineText,
			clay.TextElementConfig{fontSize = 22, textColor = {255, 255, 255, 255}},
		)
	}


}


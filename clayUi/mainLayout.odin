package clayUi

import clay "clay-odin"
import "core:fmt"
import "core:strings"
import rl "vendor:raylib"

clayToRaylibColor :: proc(color: clay.Color) -> rl.Color {
	return rl.Color{u8(color.r), u8(color.g), u8(color.b), u8(color.a)}
}

clayStringSlieceToCstring :: proc(stringSlice: clay.StringSlice) -> cstring {

	wholeString := string(stringSlice.chars[:stringSlice.length])

	return strings.clone_to_cstring(wholeString)

}


renderClayUi :: proc(
	deltaTime: f32,
	font: rl.Font,
	mouseWheelDelta: f32,
	mousePointerPos: [2]f32,
) {


	clay.SetPointerState(mousePointerPos, false)
	clay.UpdateScrollContainers(true, {0, mouseWheelDelta * 10}, deltaTime)

	renderCommands := createClayUiLayout(deltaTime)

	for i in 0 ..< i32(renderCommands.length) {

		renderCommand := clay.RenderCommandArray_Get(&renderCommands, i)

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
				font,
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


createClayUiLayout :: proc(deltaTime: f32) -> clay.ClayArray(clay.RenderCommand) {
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
			for i in 0 ..< uint(40) {
				regularLineNumberUi(i)
			}
		}
	}

	return clay.EndLayout(deltaTime)
}

regularLineNumberUi :: proc(index: uint) {

	str := fmt.tprint(index)


	if clay.UI()(
	{
		layout = {
			sizing = {width = clay.SizingFixed(40), height = clay.SizingFixed(30)},
			childAlignment = {.Center, .Center},
		},
	},
	) {
		clay.Text(str, clay.TextElementConfig{fontSize = 22, textColor = {255, 255, 255, 255}})
	}


}


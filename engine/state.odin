package engine

import clay "../clayUi/clay-odin"
import rl "vendor:raylib"

appState :: struct {
	font:                rl.Font,
	deltaTime:           f32,
	currentWindowWidth:  i32,
	currentWindowHeight: i32,
	uiRenderCommands:    clay.ClayArray(clay.RenderCommand),
	fileBuffers:         [dynamic]^FileBuffer,
}


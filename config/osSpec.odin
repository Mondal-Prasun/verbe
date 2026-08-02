package config

import "core:fmt"
import "core:sys/windows"
import rl "vendor:raylib"


checkAndSetOsConfig :: proc() {


	when ODIN_OS == .Windows {
		fmt.println("This is a windows app")
		hwnd := windows.HWND(rl.GetWindowHandle())

		if hwnd != nil {

			DWMA_CAPTION_COLOR: windows.DWORD = 35
			DWMA_TEXT_COLOR: windows.DWORD = 36

			cartionColor: windows.DWORD = 0x00000000

			textColor: windows.DWORD = 0x00FFFFFF

			windows.DwmSetWindowAttribute(
				hwnd,
				DWMA_CAPTION_COLOR,
				&cartionColor,
				size_of(cartionColor),
			)

			windows.DwmSetWindowAttribute(hwnd, DWMA_TEXT_COLOR, &textColor, size_of(textColor))
		}
	}
}


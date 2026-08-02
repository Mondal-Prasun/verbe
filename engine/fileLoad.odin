package engine

import "core:fmt"
import "core:os"
import "core:strings"


FileBuffer :: struct {
	filePath:          string,
	content:           string,
	newLineOffsetList: [dynamic]int,
}


loadFileAndIndex :: proc(fileName: string) -> (fb: ^FileBuffer, error: os.Error) {

	fileBytes, err := os.read_entire_file_from_path(fileName, context.allocator)

	if err != nil {
		fmt.printfln("cannot Load the file : %s", fileName)
		return {}, err
	}

	fb = new(FileBuffer, context.allocator)

	fb.filePath = fileName

	fb.content = string(fileBytes)


	for i in 0 ..< len(fileBytes) {
		if fileBytes[i] == '\n' {
			append(&fb.newLineOffsetList, i)
		}
	}

	return fb, nil
}


getLineString :: proc(fb: ^FileBuffer, lineNum: int) -> string {
	lineCount := len(fb.newLineOffsetList)

	if lineNum < 0 || lineNum >= lineCount {
		return ""
	}

	start := 0
	if lineNum > 0 {
		start = fb.newLineOffsetList[lineNum - 1] + 1
	}
	end := fb.newLineOffsetList[lineNum]

	start = clamp(start, 0, len(fb.content))
	end = clamp(end, start, len(fb.content))

	return strings.trim_right_space(string(fb.content[start:end]))
}


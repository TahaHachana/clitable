module clitable

// display_width returns how many terminal columns s occupies.
// Wide characters such as CJK count as two, combining marks as zero.
fn display_width(s string) int {
	return utf8_str_visible_length(s)
}

// horizontal_border builds a top, separator or bottom border line.
fn horizontal_border(widths []int, border HorizontalBorder, style BorderStyle, padding int) string {
	mut sb := []string{}
	for i, width in widths {
		sb << if i == 0 {
			match border {
				.top { style.light_down_and_right }
				.separator { style.light_vertical_and_right }
				.bottom { style.light_up_and_right }
			}
		} else {
			match border {
				.top { style.light_down_and_horizontal }
				.separator { style.light_vertical_and_horizontal }
				.bottom { style.light_up_and_horizontal }
			}
		}
		sb << style.light_horizontal.repeat(width + padding * 2)
	}
	sb << match border {
		.top { style.light_down_and_left }
		.separator { style.light_vertical_and_left }
		.bottom { style.light_up_and_left }
	}
	return sb.join('')
}

// column_widths returns the display width of each column: the widest cell,
// unless the column has a fixed width, which takes precedence.
fn column_widths(rows [][]string, columns []Column) []int {
	mut widths := []int{len: columns.len}
	for row in rows {
		for i, cell in row {
			for line in cell.split_into_lines() {
				w := display_width(line.trim_space())
				if w > widths[i] {
					widths[i] = w
				}
			}
		}
	}
	for i, column in columns {
		if fixed := column.width {
			widths[i] = if fixed < 1 { 1 } else { fixed }
		}
	}
	return widths
}

// wrap_cell splits a cell into lines no wider than width. It breaks on
// embedded newlines first, then between characters, never inside one.
fn wrap_cell(cell string, width int) []string {
	mut lines := []string{}
	for paragraph in cell.split_into_lines() {
		mut current := []rune{}
		mut current_width := 0
		for r in paragraph.runes() {
			rw := display_width(r.str())
			if current_width + rw > width && current.len > 0 {
				lines << current.string().trim_space()
				current.clear()
				current_width = 0
			}
			current << r
			current_width += rw
		}
		lines << current.string().trim_space()
	}
	if lines.len == 0 {
		lines << ''
	}
	return lines
}

// format_row builds the one or more text lines that make up a table row.
fn format_row(row []string, widths []int, style BorderStyle, padding int) string {
	wrapped := [][]string{len: row.len, init: wrap_cell(row[index], widths[index])}
	mut height := 0
	for cell_lines in wrapped {
		if cell_lines.len > height {
			height = cell_lines.len
		}
	}
	pad := ' '.repeat(padding)
	mut lines := []string{cap: height}
	for line_idx in 0 .. height {
		mut cells := []string{cap: row.len}
		for i, cell_lines in wrapped {
			text := cell_lines[line_idx] or { '' }
			cells << pad + text + ' '.repeat(widths[i] - display_width(text)) + pad
		}
		lines << style.light_vertical + cells.join(style.light_vertical) + style.light_vertical
	}
	return lines.join('\n')
}

// str renders the table as a string, without a trailing newline.
// A table with no columns renders as an empty string.
pub fn (t Table) str() string {
	if t.columns.len == 0 {
		return ''
	}
	header := t.columns.map(it.name)
	mut rows := [header]
	for row in t.rows {
		rows << row.values
	}
	style := t.border.get_style()
	widths := column_widths(rows, t.columns)
	separator := horizontal_border(widths, .separator, style, t.padding)

	mut out := []string{}
	out << horizontal_border(widths, .top, style, t.padding)
	for i, row in rows {
		if i > 0 {
			out << separator
		}
		out << format_row(row, widths, style, t.padding)
	}
	out << horizontal_border(widths, .bottom, style, t.padding)
	return out.join('\n')
}

// print_table pretty prints a table to the console.
pub fn print_table(table Table) {
	s := table.str()
	if s != '' {
		println(s)
	}
}

// print_structs pretty prints an array of structs as a table,
// with one column per struct field.
pub fn print_structs[T](structs []T) {
	print_table(table_from_structs(structs))
}

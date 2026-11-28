module clitable

fn people(border Border) Table {
	mut t := Table{
		border: border
	}
	t.add_column('Name')
	t.add_column('Age')
	t.add_column('Occupation')
	t.add_row(['Alice', '30', 'Engineer'])
	t.add_row(['Bob', '24', 'Designer'])
	t.add_row(['Charlie', '29', 'Teacher'])
	return t
}

fn test_square_border() {
	assert people(.square).str() == [
		'┌─────────┬─────┬────────────┐',
		'│ Name    │ Age │ Occupation │',
		'├─────────┼─────┼────────────┤',
		'│ Alice   │ 30  │ Engineer   │',
		'├─────────┼─────┼────────────┤',
		'│ Bob     │ 24  │ Designer   │',
		'├─────────┼─────┼────────────┤',
		'│ Charlie │ 29  │ Teacher    │',
		'└─────────┴─────┴────────────┘',
	].join('\n')
}

fn test_rounded_border() {
	lines := people(.rounded).str().split('\n')
	assert lines.first() == '╭─────────┬─────┬────────────╮'
	assert lines.last() == '╰─────────┴─────┴────────────╯'
}

fn test_ascii_border() {
	assert people(.ascii).str() == [
		'+---------+-----+------------+',
		'| Name    | Age | Occupation |',
		'+---------+-----+------------+',
		'| Alice   | 30  | Engineer   |',
		'+---------+-----+------------+',
		'| Bob     | 24  | Designer   |',
		'+---------+-----+------------+',
		'| Charlie | 29  | Teacher    |',
		'+---------+-----+------------+',
	].join('\n')
}

fn test_double_border() {
	lines := people(.double).str().split('\n')
	assert lines[0] == '╔═════════╦═════╦════════════╗'
	assert lines[1] == '║ Name    ║ Age ║ Occupation ║'
	assert lines[2] == '╠═════════╬═════╬════════════╣'
	assert lines.last() == '╚═════════╩═════╩════════════╝'
}

fn test_heavy_border() {
	lines := people(.heavy).str().split('\n')
	assert lines[0] == '┏━━━━━━━━━┳━━━━━┳━━━━━━━━━━━━┓'
	assert lines[2] == '┣━━━━━━━━━╋━━━━━╋━━━━━━━━━━━━┫'
	assert lines.last() == '┗━━━━━━━━━┻━━━━━┻━━━━━━━━━━━━┛'
}

fn test_column_width_wraps() {
	mut t := people(.ascii)
	t.columns[2].width = 15
	t.rows[0] = Row.new(['Alice', '30', 'Senior Software Engineer'])
	assert t.str() == [
		'+---------+-----+-----------------+',
		'| Name    | Age | Occupation      |',
		'+---------+-----+-----------------+',
		'| Alice   | 30  | Senior Software |',
		'|         |     | Engineer        |',
		'+---------+-----+-----------------+',
		'| Bob     | 24  | Designer        |',
		'+---------+-----+-----------------+',
		'| Charlie | 29  | Teacher         |',
		'+---------+-----+-----------------+',
	].join('\n')
}

fn test_embedded_newline() {
	mut t := Table{
		border: .ascii
	}
	t.add_column('Note')
	t.add_row(['one\ntwo'])
	assert t.str() == [
		'+------+',
		'| Note |',
		'+------+',
		'| one  |',
		'| two  |',
		'+------+',
	].join('\n')
}

fn test_padding() {
	mut t := Table{
		border:  .ascii
		padding: 0
	}
	t.add_column('A')
	t.add_row(['xyz'])
	assert t.str() == '+---+\n|A  |\n+---+\n|xyz|\n+---+'
}

fn test_header_only() {
	mut t := Table{}
	t.add_column('Only header')
	assert t.str() == [
		'┌─────────────┐',
		'│ Only header │',
		'└─────────────┘',
	].join('\n')
}

fn test_no_columns() {
	assert Table{}.str() == ''
}

fn test_unicode_alignment() {
	mut t := Table{}
	t.add_column('City')
	t.add_column('Name')
	t.add_row(['Zürich', '日本語'])
	assert t.str() == [
		'┌────────┬────────┐',
		'│ City   │ Name   │',
		'├────────┼────────┤',
		'│ Zürich │ 日本語 │',
		'└────────┴────────┘',
	].join('\n')
}

fn test_wide_characters_wrap_whole() {
	assert wrap_cell('日本語', 4) == ['日本', '語']
}

struct Person {
	name string
	age  int
}

fn test_table_from_structs() {
	t := table_from_structs([Person{'Alice', 30}, Person{'Bob', 24}])
	assert t.columns.map(it.name) == ['name', 'age']
	assert t.rows.map(it.values) == [['Alice', '30'], ['Bob', '24']]
}

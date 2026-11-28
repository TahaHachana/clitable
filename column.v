module clitable

// Column is a table column. When width is set, cells wider than it wrap
// onto extra lines; otherwise the column fits its widest cell.
pub struct Column {
pub mut:
	name  string
	width ?int
}

fn Column.new(name string) Column {
	return Column{
		name: name
	}
}

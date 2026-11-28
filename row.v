module clitable

// Row is one line of table data, with one value per column.
pub struct Row {
	values []string
}

fn Row.new(values []string) Row {
	return Row{
		values: values
	}
}

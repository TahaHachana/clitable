# clitable

Pretty-print tables in the terminal from [V](https://vlang.io/).

```
┌─────────┬─────┬────────────┐
│ Name    │ Age │ Occupation │
├─────────┼─────┼────────────┤
│ Alice   │ 30  │ Engineer   │
├─────────┼─────┼────────────┤
│ Bob     │ 24  │ Designer   │
├─────────┼─────┼────────────┤
│ Charlie │ 29  │ Teacher    │
└─────────┴─────┴────────────┘
```

## Features

- Five border styles: square, rounded, ASCII, double and heavy
- Fixed column widths with automatic wrapping, plus support for newlines inside cells
- Correct alignment for accented letters and wide (CJK) characters in the terminal
  (web fonts, such as GitHub's code blocks, may not draw CJK at exactly double width)
- Print an array of structs directly, with one column per field
- Render to a `string` with `table.str()` to log, write to a file or test the output

## Installation

Requires V 0.5.2 or newer.

```sh
v install --git https://github.com/TahaHachana/clitable
```

## Quick start

```v
import clitable

mut table := clitable.Table{}

table.add_column('Name')
table.add_column('Age')
table.add_column('Occupation')

table.add_row(['Alice', '30', 'Engineer'])
table.add_row(['Bob', '24', 'Designer'])
table.add_row(['Charlie', '29', 'Teacher'])

clitable.print_table(table) // or: println(table)
```

This prints the table shown at the top of this page.

## Getting a string instead of printing

`Table` implements `str()`, so you can use the rendered table anywhere a string fits:

```v
text := table.str() // no trailing newline
println('Report:\n${table}') // string interpolation works too
```

## Border styles

Set `border` when you create the table:

```v
mut table := clitable.Table{
	border: .rounded
}
```

| `.square` (default) | `.rounded` | `.ascii` |
| --- | --- | --- |
| <pre>┌──────┬─────┐<br>│ Name │ Age │<br>├──────┼─────┤<br>│ Bob  │ 24  │<br>└──────┴─────┘</pre> | <pre>╭──────┬─────╮<br>│ Name │ Age │<br>├──────┼─────┤<br>│ Bob  │ 24  │<br>╰──────┴─────╯</pre> | <pre>+------+-----+<br>\| Name \| Age \|<br>+------+-----+<br>\| Bob  \| 24  \|<br>+------+-----+</pre> |

| `.double` | `.heavy` |
| --- | --- |
| <pre>╔══════╦═════╗<br>║ Name ║ Age ║<br>╠══════╬═════╣<br>║ Bob  ║ 24  ║<br>╚══════╩═════╝</pre> | <pre>┏━━━━━━┳━━━━━┓<br>┃ Name ┃ Age ┃<br>┣━━━━━━╋━━━━━┫<br>┃ Bob  ┃ 24  ┃<br>┗━━━━━━┻━━━━━┛</pre> |

## Column width and wrapping

By default each column is as wide as its widest cell. Give a column a fixed `width` and longer cells wrap onto extra lines:

```v
mut table := clitable.Table{
	border: .ascii
}
table.add_column('Name')
table.add_column('Age')
table.add_column('Occupation')
table.columns[2].width = 15

table.add_row(['Alice', '30', 'Senior Software Engineer'])
table.add_row(['Bob', '24', 'Designer'])
table.add_row(['Charlie', '29', 'Teacher'])

clitable.print_table(table)
```

```
+---------+-----+-----------------+
| Name    | Age | Occupation      |
+---------+-----+-----------------+
| Alice   | 30  | Senior Software |
|         |     | Engineer        |
+---------+-----+-----------------+
| Bob     | 24  | Designer        |
+---------+-----+-----------------+
| Charlie | 29  | Teacher         |
+---------+-----+-----------------+
```

Wrapping happens at the column width, between characters, not at word boundaries. A `\n` inside a cell always starts a new line.

## Padding

`padding` is the number of spaces on each side of a cell (default `1`):

```v
mut table := clitable.Table{
	padding: 2
}
```

```
┌──────────┬───────────────┐
│  City    │  Country      │
├──────────┼───────────────┤
│  Zürich  │  Switzerland  │
├──────────┼───────────────┤
│  Kyoto   │  Japan        │
└──────────┴───────────────┘
```

## Printing structs

```v
import clitable

struct Person {
	name       string
	age        int
	occupation string
}

persons := [
	Person{'Alice', 30, 'Engineer'},
	Person{'Bob', 24, 'Designer'},
	Person{'Charlie', 29, 'Teacher'},
]

clitable.print_structs(persons)
```

```
┌─────────┬─────┬────────────┐
│ name    │ age │ occupation │
├─────────┼─────┼────────────┤
│ Alice   │ 30  │ Engineer   │
├─────────┼─────┼────────────┤
│ Bob     │ 24  │ Designer   │
├─────────┼─────┼────────────┤
│ Charlie │ 29  │ Teacher    │
└─────────┴─────┴────────────┘
```

Each field becomes a column named after the field, and values are converted with `.str()`. To set widths or a border first, use `clitable.table_from_structs(persons)` to get a `Table`.

## API

| Item | Description |
| --- | --- |
| `Table{ border, padding }` | A table. `border` defaults to `.square`, `padding` to `1`. |
| `table.add_column(name)` | Append a column. |
| `table.add_row(values)` | Append a row. Panics if `values.len` differs from the number of columns. |
| `table.columns[i].width = n` | Fix a column's width; longer cells wrap. |
| `table.str()` | Render the table to a string. A table with no columns renders as `''`. |
| `print_table(table)` | Print the table followed by a newline. |
| `table_from_structs(array)` | Build a `Table` from an array of structs. |
| `print_structs(array)` | Shortcut for `print_table(table_from_structs(array))`. |
| `Border` | `.square`, `.rounded`, `.ascii`, `.double`, `.heavy` |

## Development

```sh
v test .                       # run the tests
v run examples/simple.vsh      # run an example (needs the module installed or linked)
v fmt -verify . && v vet -W .  # formatting and lint
```

The `examples/` folder has one script for each border style, one for column widths and one for structs.

## License

MIT

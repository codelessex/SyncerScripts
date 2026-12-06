# ssx

ssx is a small programming language for beginners. You write a plain text file ending in `.ss`, and the `ssx` program runs it.

ssx can also:
- run a small web server (routes),
- read and write an SQLite database,
- open a game window with shapes and keyboard input.

Every example in this file was run with ssx before being written here.

In the examples, `ssx` means the program you received, `ssx_linux_x86_64`. You can rename it to `ssx` or keep the full name.

---

## Install

Linux, Termux:

    curl -fsSL https://raw.githubusercontent.com/codelessex/SyncerScripts/main/install.sh | sh

Windows (PowerShell):

    irm https://raw.githubusercontent.com/codelessex/SyncerScripts/main/install.ps1 | iex

Both scripts download `ssx` from the GitHub release `0.0.1`, put it in your PATH, and print its version.

- Linux: installed to `~/.local/bin/ssx`. The PATH line is added to `~/.bashrc` (and `~/.zshrc` or `~/.profile` when they exist).
- Termux: installed to `$PREFIX/bin/ssx`, which is already on the PATH.
- Windows: installed to `%LOCALAPPDATA%\ssx\bin\ssx.exe`. The folder is added to your user PATH. Open a new terminal afterwards.

To install another release, set `SSX_VERSION` first, for example `SSX_VERSION=0.0.2`.

---

## Editor support

- **VS Code:** install the `ssx-language-0.0.1.vsix` package with
  **Extensions: Install from VSIX**.
- **Acode:** install `ssx-acode-plugin.zip` with Acode's plugin installer. The
  plugin adds syntax highlighting for `.ss` and `.ssx` files.
- **MT Manager:** open `ssx.mtsx` in MT Manager to install the SSX syntax
  highlighting rules.

---

## Part 1: Your first program

Create a file called `hello.ss`:

    fn main() {
      print("Hello, world!");
    }

Run it:

    ssx run hello.ss

Output:

    Hello, world!

Things to notice:
- Every program needs a `fn main() { ... }`. The program starts there.
- A semicolon is optional at the end of a line or just before `}`. The two separators in a `for` header are still required.
- `print` shows text or numbers on the screen. It can take several values, separated by commas. They are printed with spaces between them.
- Text goes in double quotes `"..."`.

---

## Part 2: Variables and types

A variable is a named box that holds a value.

    fn main() {
      let age = 20;
      let name: String = "Ana";
      const pi: Float64 = 3.14;
      age = age + 1;
      print(name, age, pi);
    }

Output:

    Ana 21 3.14

- `let` creates a variable you can change later.
- `const` creates a variable that never changes. A `const` must have a type, like `: Float64`.
- `let` may leave out the type. ssx then picks it from the value. A whole number becomes `Int64`, and a number with a dot becomes `Float64`.
- You can write the type yourself: `let age: Int64 = 20;`.

### The types

| Type      | What it holds                       | Example          |
|-----------|-------------------------------------|------------------|
| `Int32`   | whole numbers, small range          | `let n: Int32 = 5;` |
| `Int64`   | whole numbers, large range          | `let n = 5;`     |
| `Float32` | numbers with a dot, less precise    | `let f: Float32 = 2.5;` |
| `Float64` | numbers with a dot                  | `let f = 2.5;`   |
| `Bool`    | `true` or `false`                   | `let ok = true;` |
| `String`  | text (`Text` also works)            | `let s = "hi";`  |
| `Array`   | an ordered, mutable list             | `let a: Array = [];` |
| `Any`     | any value, including object literals | `let item: Any = {"name": "Ana"};` |
| `Object`  | alias for `Any`                      | `let item: Object = {name: "Ana"};` |

Int32 and Int64 can be mixed in one calculation. So can Float32 and Float64. Other mixes, like a number and a text, are an error.
In an `Any` object literal, keys may be identifiers or quoted strings. Properties
can be read or assigned with dot notation; `stringify(object)` converts it to JSON.
Use `Any[]` for a mixed-value array and `String[]` for a string-only array. `Array`
remains available for an inferred-element array.

    let response: Any = {"names": ["Ana", "Bo"], "active": true}
    let mixed: Any[] = [response, "ready", 3]
    let names: String[] = ["Ana", "Bo"]

Array items must have one consistent type unless the array is explicitly `Any[]`.

If a value is too big for its type, ssx stops with an error. For example, `let small: Int32 = 99999999999;` is an error.

### Comments

Anything after `//` is ignored:

    let x = 5; // this is a comment

---

## Part 3: Doing math

    fn main() {
      print(7 + 3, 7 - 3, 7 * 3, 7 / 2, 7 % 2);
    }

Output:

    10 4 21 3 1

- `/` on whole numbers throws away the remainder, so `7 / 2` is `3`.
- `%` gives the remainder, so `7 % 2` is `1`.
- Dividing by zero is an error.
- `%` only works on whole numbers.

Use `*` and `/` before `+` and `-`, just like in school math. Use parentheses when you want a different order: `(2 + 3) * 4` is `20`.

### Comparing and combining

    fn main() {
      let a = 5;
      print(a > 3, a == 5, a != 5);
      print(a > 3 && a < 10, !(a > 3));
    }

Output:

    true true false
    true false

- `==` equal, `!=` not equal, `<`, `<=`, `>`, `>=`
- `&&` means "and", `||` means "or", `!` means "not"

Text can be joined with `+`:

    fn main() {
      print("Hello, " + "Budi");
    }

---

## Part 4: Making decisions

    fn main() {
      let score = 75;
      if (score >= 90) {
        print("A");
      } else if (score >= 70) {
        print("B");
      } else {
        print("C");
      }
    }

Output:

    B

- The condition must be in round brackets `( )`.
- It must be true or false. A number alone is not allowed. Write `if (n != 0)`, not `if (n)`.
- `else if` and `elif` both work.
- The `else` can be on the next line after the `}`.

---

## Part 5: Repeating things

### while

Repeats while the condition is true:

    fn main() {
      let i = 1;
      while (i <= 3) {
        print("count", i);
        i = i + 1;
      }
    }

### for

Good when you know how many times to repeat:

    fn main() {
      for (let j = 0; j < 3; j = j + 1) {
        print("step", j);
      }
    }

The three parts are: start, check, and step after each round.

### do ... while

Runs at least once, then checks the condition:

    fn main() {
      let i = 0;
      do {
        i = i + 1;
      } while (i < 3);
      print(i);
    }

Output: `3`

### break and continue

- `break` stops the loop completely.
- `continue` skips the rest of this round and goes to the next one.

    fn main() {
      for (let i = 1; i <= 6; i = i + 1) {
        if (i % 2 == 0) { continue; }
        if (i == 5) { break; }
        print(i);
      }
    }

Output: `1` and `3`

---

## Part 6: Functions

A function is a named piece of code you can reuse.

    fn add(a: Int64, b: Int64) {
      return a + b;
    }

    fn show(label: String, value: Int64) {
      print(label, value);
    }

    fn main() {
      let total = add(2, 3);
      show("total", total);
    }

Output:

    total 5

- Parameters list their type: `a: Int64`.
- `return` sends a value back. Without `return`, the function gives nothing back.
- A function can be used before its line in the file. The order of functions does not matter.
- A function cannot see the variables of the function that called it. Pass values in as parameters.

---

## Part 7: Structs (grouping values)

A struct groups related values under one name.

    struct Point { x: Int64, y: Int64 }

    fn main() {
      let p = Point { x: 3, y: 4 };
      p.x = 10;
      print("x is", p.x, "y is", p.y);
    }

Output:

    x is 10 y is 4

- Declare the struct once, outside `main`.
- Read a field with `p.x`. Change it with `p.x = 10;`.

---

## Part 8: Text tricks

### Template strings

Put backticks around text, and put a variable or a calculation inside `{ }`:

    fn main() {
      let who = "Budi";
      print(`Hi {who}, 1 + 2 is {1 + 2}.`);
    }

Output:

    Hi Budi, 1 + 2 is 3.

To print a real `{` or `}`, write it twice: `{{` and `}}`.

### Length

    print(len("abcd"));

Output: `4`

### Arrays

Arrays use square brackets. Items in an array have the same type; use an empty array with `push` to build one incrementally.

    let scores = [10, 20]
    scores[1] = 25
    push(scores, 30)
    print(scores[0], scores.length, len(scores))

`push(array, value)` appends a value and returns the new length. Array indexes start at `0`; an invalid index is an error.

### Native HTML

Write markup directly inside `html { ... }`. `{expression}` inserts a value and HTML-escapes it.

    struct User { name: String }

    fn Title(prefix: String, name: String) {
      return html { <h1>{prefix} {name}</h1> }
    }

    fn home() {
      let user = User { name: "Ana" }
      return html {
        <script type="text/ssx">
          fn hi() { print("Clicked") }
          fn increment() {
            let count = state("counter", 0)
            setState("counter", count + 1)
          }
        </script>
        <Title name={user.name} prefix="Halo" />
        <button onClick={hi}>Klik</button>
        <p data-ssx-state="counter">0</p>
        <button onClick={increment}>Tambah</button>
      }
    }

`<script type="text/ssx">` compiles its SSX function declarations to JavaScript in the generated page (`print` becomes `console.log`). Use function-valued event props such as `onClick={hi}`; supported events include click, double-click, input, change, submit, keydown, keyup, focus, and blur. Ordinary `<script>` blocks are preserved as JavaScript. The HTML block is an expression, so it can be returned from a function or used as a value. Static markup and attributes are preserved as written.

Functions that return `html { ... }` can be used as uppercase components. Named attributes map to function parameters; use `{expression}` for dynamic props. Components can also accept nested markup through a `children: String` parameter:

    fn Panel(children: String) {
      return html { <section>{children}</section> }
    }

    fn home() {
      return html { <Panel><strong>Nested content</strong></Panel> }
    }

Child markup is passed as trusted HTML; ordinary interpolated values remain HTML-escaped.

The compiled-script `state(key, initial)` and `setState(key, value)` functions provide minimal browser state. Add `data-ssx-state="key"` to an element to update its text when that state changes. This is a small binding mechanism, not React hooks or full component re-rendering.

Same-origin links are navigated client-side: SSX updates the page and URL, and supports browser back/forward. External links and unsupported responses use normal browser navigation.

### Newlines and quotes inside text

Use `\n` for a new line, `\t` for a tab, `\"` for a double quote, and `\\` for a backslash.

---

## Part 9: When something goes wrong

ssx stops and shows a report like this:

    error: use of moved value 'a' (Text and Array values move when assigned to another variable)
      --> hello.ss:4:9
       4 |   print(a);
         |         ^
      hint: set a breakpoint on this line and inspect the variables with the debugger.
      debug: ssx debug hello.ss --break 4

How to read it:
- The first line says what is wrong.
- `-->` gives the file, line, and column.
- The lines below show your code, with `^` under the problem.
- `hint` is a suggestion.

### Common mistakes

| Message (short)                        | What to do                                              |
|----------------------------------------|---------------------------------------------------------|
| `expected ';' or end of line`          | Check statement boundaries and the `for` header separators. |
| `unknown variable 'x'`                 | Declare it with `let x = ...;` before using it. Check the spelling. |
| `unknown function 'x'`                 | Check the spelling, or write the `fn x(...)` for it.   |
| `const 'x' needs a type`               | Write the type: `const x: Int64 = 5;`.                 |
| `cannot assign to constant 'x'`        | Use `let` if the value must change.                    |
| `operands have different types`        | Change one side so both are the same kind (for example number and number). |
| `condition must be Bool`               | Put a comparison in the `if`, like `if (n > 0)`.       |
| `division by zero`                     | Check the divisor first with an `if`.                  |
| `use of moved value 'x'`               | A Text value was given to another variable, so the first name can't be used. Use a new `let` to copy it, or only use the new name. |

### try and catch

When a piece of code might fail, you can handle the failure yourself:

    fn main() {
      try {
        let small: Int32 = 99999999999;
        print("never printed");
      } catch {
        print("caught the error");
      }
      print("the program keeps going");
    }

Output:

    caught the error
    the program keeps going

Errors inside `try` are not printed, so check your code carefully if something seems silently skipped.

---

## Part 10: Splitting code into files

Put helper functions in another file, for example `mathhelp.ss`:

    export { twice };

    fn twice(n: Int64) {
      print(n * 2);
    }

Use it from `main.ss`:

    import "mathhelp.ss" as m;

    fn main() {
      m.twice(21);
    }

Output: `42`

- Only functions listed in `export { ... };` can be used from outside.
- The file path is relative to the file that does the importing.

## Telegram Bot API helper

The [`telegram.ss`](telegram.ss) module wraps common Telegram Bot API methods
and provides `apiCall` for any method. See the [Telegram setup and API
guide](docs/telegram-bot-api.md) and the [polling echo bot example](examples/telegram_bot.ss).
The example reads `TELEGRAM_BOT_TOKEN` from the environment; do not commit bot
tokens to source control.

---

## Part 11: Making a web server

Routes say which code runs for which web address.

Create `server.ss`:

    route GET "/hello/:name" {
      print("request:", param("name"));
      return html { <p>Hi {param("name")}</p> }
    }

    route GET "/search" {
      return html { <p>You searched for {param("q")}</p> }
    }

    route POST "/form" {
      return html { <p>Received {param("who")}</p> }
    }

Start it:

    ssx run server.ss -P 8080

Then open `http://localhost:8080/hello/ana` in a browser, or use curl:

    curl localhost:8080/hello/ana
    curl "localhost:8080/search?q=tea"
    curl -X POST -d "who=budi" localhost:8080/form

Things to know:
- `:name` in a path is a variable part of the address. Read it with `param("name")`.
- `param("q")` also reads `?q=...` from the address, and reads form fields sent by POST.
- `return html { ... }` creates the browser response. `print(...)` logs to the terminal, like `console.log`, and does not add content to the response.
- Pick the response code with `status(404);` before returning a response.
- `redirect("/hello/ana");` sends the browser to another address.
- For JSON, return it: `return json("{\"ok\": true}");`.
- A matching path with the wrong method gets 405. A path with no route gets 404.
- Once you have routes, `main` is not run for each request.

---

## Part 12: Using a database (SQLite)

You need SQLite installed on your machine. Then:

    fn main() {
      dbOpen("notes.db");
      dbExec("CREATE TABLE IF NOT EXISTS notes (id INTEGER, text TEXT)");
      dbExec("INSERT INTO notes VALUES (?, ?)", 1, "buy milk");

      let rows = dbQuery("SELECT text FROM notes");
      print("rows found:", rows);
      print("first row:", dbCell(0, 0));
    }

- `dbOpen(file)` opens the database file. It is created if it does not exist.
- `dbExec(sql, ...)` runs a change: create, insert, update, or delete. Each `?` is filled by the next value in order.
- `dbQuery(sql, ...)` runs a select. It returns the number of rows found.
- `dbCell(row, col)` reads one value from the last query. Rows and columns start at 0.
- Values from `dbCell` are always text, even numbers.
- `dbCols()` gives the number of columns. `dbLastId()` gives the id of the last inserted row.

---

## Part 13: Making a game

You need SDL2 installed on your machine. Then:

    fn main() {
      windowOpen(320, 240, "my first game");
      let x = 0;
      while (!windowShouldClose()) {
        if (inputDown("right")) { x = x + 2; }
        drawClear(0, 0, 40);
        drawRect(x, 100, 40, 40, 255, 128, 0);
        drawPresent();
        frameWait(60);
      }
      windowClose();
    }

Run it and hold the right arrow key. The orange square moves.

What each part does:
- `windowOpen(width, height, "title")` opens the window. Call it once, first.
- `windowShouldClose()` is true after the window's close button is pressed. Call it once at the start of each frame. It also reads the keyboard.
- `inputDown("a")` is true while the key is held down. `inputPressed("a")` is true only in the first frame of a key press.
- Key names: `a` to `z`, `0` to `9`, `enter`, `escape`, `backspace`, `tab`, `space`, `left`, `right`, `up`, `down`, `lctrl`, `lshift`, `rctrl`, `rshift`.
- `drawClear(r, g, b)` fills the window with a color. Each color value is from 0 to 255.
- `drawRect(x, y, width, height, r, g, b)` draws a filled rectangle.
- `drawPresent()` shows what you drew. Call it once per frame, after drawing.
- `frameWait(fps)` waits so the loop runs at about that many frames per second.
- `dt()` is the time in seconds since the last frame. Use it to move things at the same speed on any computer.
- `timeNow()` is the current time in seconds.
- `mouseX()` and `mouseY()` give the mouse position in the window.

Note: `drawText` (writing words in the window) is not available yet.

---

## Part 14: Built-in function list

Core: `print`, `len`, `push`, `debug`, `warn`, `error`, `env`, `osName`, `cwd`, `fileRead`, `fileWrite`, `randomBytes`, `cryptoBytes`, `toString`, `stringify`, `toOwned`, `urlEncode`, `jsonGet`, `jsonHas`, `jsonLength`, `parseInt`, `startsWith`, `indexOf`, `substring`.

HTTP: `fetch`.

Web (used with `route`): `path`, `method`, `param`, `body`, `status`, `redirect`, `cookie`, `setCookie`, `session`, `contentType`, `json`, `cors`, `logRequest`, `htmlEscape`, `render`.
- `render(template, key, value, ...)` fills `{{key}}` placeholders in a text template and escapes the values for HTML, so user input is safe.

Database: `dbOpen`, `dbExec`, `dbQuery`, `dbCell`, `dbCols`, `dbLastId`.

Game: `windowOpen`, `windowClose`, `windowShouldClose`, `inputDown`, `inputPressed`, `mouseX`, `mouseY`, `timeNow`, `dt`, `frameWait`, `drawClear`, `drawRect`, `drawPresent`.

Commands:

    ssx run FILE                 run the program (fn main)
    ssx run FILE -P PORT         run as a web server on localhost:PORT
    ssx check FILE               check the file for mistakes, without running it
    ssx lint FILE                same as check
    ssx fmt FILE                 remove extra spaces at the end of lines
    ssx watch FILE               check again each time the file is saved
    ssx debug FILE --break 12    run with a breakpoint on line 12
    ssx install                  download the libraries listed in ssx.toml
    ssx --version
    ssx --self-test

### HTTP and JSON helpers

`fetch` makes a synchronous HTTP/HTTPS request using native sockets and TLS:
WinHTTP on Windows, and sockets with OpenSSL on Linux, macOS, FreeBSD, and
Termux. The SSX runtime and `ssx install` do not require curl or libcurl.
It follows HTTP/HTTPS redirects, uses a 5-second connect timeout and 20-second
I/O timeouts, and rejects response bodies larger than 8 MiB:

    let response = fetch("https://example.com/data")
    let posted = fetch("https://example.com/api", "POST", "{\"name\":\"Ana\"}", "application/json")
    print(response.status, response.ok, response.body)

The method and body are optional (`GET` is the default); methods must be
uppercase. The optional fourth argument sets the request `Content-Type`.
`response` has `status` (Int64), `ok` (Bool for 2xx status), and `body` (Text).
Binary response bodies are rejected; `fetch` is a text API, not a file downloader.
Errors such as DNS, TLS, timeout, and response-size failures stop the program
with an error rather than returning an empty response.

Other useful built-ins:

- `urlEncode(text)` percent-encodes text for URL query parameters.
- `jsonGet(jsonText, "result[0].name")` returns a decoded string or raw JSON
  for a number, boolean, null, object, or array.
- `jsonHas(jsonText, path)` checks whether an optional field exists.
- `jsonLength(jsonArrayOrObject)` counts top-level array items or object keys.
- `parseInt(text)` converts a decimal integer to Int64 and errors on invalid or
  out-of-range input.
- `startsWith(text, prefix)` checks a prefix; `indexOf(text, search)` returns a
  zero-based byte index or `-1`.
- `substring(text, start, end)` copies a half-open range using UTF-8 byte
  indexes (`end` is exclusive).
- `env("NAME")` reads one environment variable. Bind several at once with
  `let { SECRET_BLABLA, GOONERS } = env()`; each binding is Text. Missing
  variables are bound to an empty string, matching `env("NAME")`.
- `stringify(value)` converts an SSX scalar, array, or struct to JSON text.
- `toString(value)` converts a scalar to readable text; arrays and structs use
  JSON text.
- `toOwned(value)` deep-copies Text, Array, and Struct values into new owned
  storage; numbers and booleans are copied directly.

Method spellings are also available where a receiver makes sense:
`value.toString()`, `value.stringify()`, and `value.toOwned()`.
`response.json()` returns and validates a response's JSON body; use
`response.json().parse("result[0].name")` to extract a path. SSX currently
returns JSON values as Text rather than creating dynamically typed objects.

---

## Part 15: Using libraries from GitHub

A library is a folder of ssx code that other programs can use. `ssx install` downloads libraries for your project.

You need two files for a project:

- `ssx.toml` lists the libraries your project uses.
- Each library has an `ssx.json` file at its top level, which says what the library is.

### Step 1: list the libraries in ssx.toml

    # my project's libraries
    [dependencies]
    mylib = { github = "someone/mylib", version = "v1.2.0" }
    other = { url = "https://example.com/other-1.0.0.tar.gz", version = "1.0.0" }

- The name on the left (`mylib`) is how your code imports the library.
- `github = "user/repo"` downloads the release tag you give in `version`. The tag must be the one from GitHub, for example `v1.2.0`.
- `url = "..."` downloads any `.tar.gz` file from the internet. Use it when a library is not on GitHub.
- `version` is checked against the library, so you always get the version you asked for.

### Step 2: install

    ssx install

Output:

    installing mylib from https://github.com/someone/mylib/archive/refs/tags/v1.2.0.tar.gz
    installed mylib 1.2.0

The libraries go into a folder called `ssx_modules/`. Do not edit that folder by hand. Delete it and run `ssx install` again if you want a clean copy.

### Step 3: use the library

    import "mylib" as m;

    fn main() {
      m.hello("Ana");
    }

- The import name is the name from `ssx.toml`.
- Only the functions the library lists in its `export { ... };` line can be used.
- The file that runs is the `main` value from the library's `ssx.json` (default `main.ss`).

### What a library's ssx.json looks like

    {
      "name": "mylib",
      "version": "1.2.0",
      "main": "src/main.ss"
    }

- `name` must match the name you used in `ssx.toml`.
- `version` must match the `version` in `ssx.toml`. A leading `v` is ignored when comparing, so `v1.2.0` and `1.2.0` match.
- `main` is the file that contains the library's code. If you leave it out, `main.ss` is used.

### OpenSSL and zlib (installed for you)

`ssx install` downloads HTTPS archives and extracts gzip files. On POSIX
systems it needs OpenSSL's runtime libraries and zlib; Windows uses its built-in
WinHTTP for HTTPS and needs zlib. If libraries are missing, the installer offers
to install them with your system package manager:

| Where you are          | Tool used                                  |
|------------------------|--------------------------------------------|
| Windows                | `winget`                                   |
| Termux (Android)       | `pkg`                                      |
| FreeBSD                | `pkg`                                      |
| macOS                  | `brew`                                     |
| Alpine Linux           | `apk`                                      |
| Debian / Ubuntu        | `apt-get`                                  |
| Fedora                 | `dnf`                                      |
| RHEL / CentOS          | `yum`                                      |
| Arch Linux             | `pacman`                                   |
| openSUSE               | `zypper`                                   |

Before it runs anything, ssx prints the exact commands, for example:

    Native HTTPS support and zlib are needed. Installing with apt (Debian/Ubuntu):
      $ apt-get update
      $ apt-get install -y libssl3t64 zlib1g || apt-get install -y libssl3 zlib1g

Notes:
- On Linux, ssx uses `sudo` when you are not root. You may be asked for your password.
- If the libraries are already installed, nothing is installed again.
- On POSIX systems, plain `http://` requests use sockets directly; HTTPS uses OpenSSL.
- If automatic installation does not work, ssx prints a **WARNING** with the reason and the install command for your system. Run that command yourself, then run `ssx install` again.

Environment variables:
- `SSX_NO_AUTO_INSTALL=1`: print the install commands but do not run them. Run them yourself, then run `ssx install`.
- `SSX_INSTALL_DRY_RUN=1`: show the install commands for this machine and stop, without running anything.

You do not need the `curl` or `tar` programs.

### Problems with install

| Message                                    | What it means                                              |
|--------------------------------------------|------------------------------------------------------------|
| `no ssx.toml in this folder`               | Create `ssx.toml` in the folder where you run `ssx install`. |
| `needs a version`                          | GitHub libraries need `version = "tag"`.                   |
| `calls it 'x' but its ssx.json says 'y'`   | Change the name in `ssx.toml` or in the library's `ssx.json`. |
| `asks for 1.0.9 but ssx.json has 1.0.0`    | Change the version in `ssx.toml` to match the library.     |
| `download failed`                          | Check the URL and your internet connection.                |
| `WARNING ... no supported package manager` | Install OpenSSL (POSIX only) and zlib by hand (the warning lists commands), then run `ssx install` again. |
| `WARNING ... automatic install is turned off` | You set `SSX_NO_AUTO_INSTALL`. Run the printed commands yourself. |
| `WARNING ... this command failed`          | The package step failed. Run the command shown, with sudo if needed. |
| `WARNING ... still cannot be loaded`       | The libraries were installed but ssx cannot find them. Check the install output. |

A failed install can leave files behind in `ssx_modules/`. Delete that folder and try again.

---

## Limits

- In `run` mode, memory is released when the program exits. A loop that builds many strings keeps them until then, so keep big loops light.
- SSX is interpreted by a C runtime. It can be optimized, but it cannot be guaranteed to run faster than optimized native C or Rust for every workload; benchmark the program that matters.
- The stack trace always names `main` as the current function.
- Errors caught by `try` are not printed, so a silently caught error can hide a bug.
- `drawText` is not implemented yet.
- The file only runs on Linux x86-64 for now. Windows, macOS, and Termux builds are not available yet.
- Keyboard and mouse input have not been tested with real key presses on a desktop.
- Float32 math is still done with 64-bit numbers, so results can differ slightly from true 32-bit math.
- `ssx install` has no lock file, so each install gets whatever the `version` tag points to. Libraries do not install their own libraries (no nested dependencies).
- The reader for `ssx.json` is simple. Write it as plain JSON with no escape characters in the text values.
- Long file names inside library archives may not unpack correctly.

---

## Memory safety

ssx is designed so that a value has one owner at a time:

- **Text moves.** `let b = a;` gives the text to `b`, and the checker stops any later use of `a` before the program runs. Two names never own the same text, so the same memory is never freed twice or read after it is freed.
- **Arrays move and are bounds-checked.** Indexes must be non-negative and less than the array length; invalid reads and writes report an error.
- **Structs are shared, not moved.** `let b = a;` on a struct makes `a` and `b` point to the same struct, so changing `b.x` also changes `a.x`. Make a new struct if you want an independent copy.
- **Checked sizes.** Allocation multiplication, string-buffer growth, array growth, and temporary allocation tracking check for size overflow before allocating.
- **Request cleanup.** Temporary allocations made while handling a web request are released after the response. A hash index keeps realloc tracking from requiring a linear scan; its storage is reused across requests.
- **Data boundaries.** HTML interpolation escapes ordinary values, event callbacks accept only function identifiers, and cookie-bearing web responses are marked `private, no-store`.
- **Index checks.** Out-of-range array and `dbCell` indexes, and bad key names, are errors with a message, not crashes.
- **Errors do not corrupt memory.** A runtime error stops that program or request cleanly. In a web server, the request gets a 500 page and the server keeps running.

Memory use by mode:

- **Web server (`run FILE -P PORT`).** Request-temporary values (text, struct values, database rows, decoded form and query values) are freed after the response. The temporary allocation index and its high-water storage are reused; configured offline paths remain for the lifetime of the server.
- **Scripts (`run FILE`).** Memory is released when the program ends.

Tips for safe, clear code:

- Use `htmlEscape` only when you do not use `render`. `render` already escapes its values, so escaping twice shows `&amp;lt;`.
- Read cookies with `cookie("name")`. It returns an empty text when the cookie is not sent.

## Debugging

    ssx debug hello.ss --break 4

The program pauses at line 4. The debugger protocol is meant for the VS Code extension, so from a plain terminal it mostly prints the state at the breakpoint.

---

## Tests

The `ssx_tests` folder has small programs to try:
- `beginner/` has the examples from this file.
- The other files check methods, struct fields, scope, moves, SQLite, the game loop, and web routes (`server.ss` uses `lib.ss`).

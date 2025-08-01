# Syntax Highlighting Guide

This document explains how to properly use syntax highlighting in your Jekyll + AsciiDoc blog.

## Configuration

The site uses **PrismJS** as the primary syntax highlighter with the following setup:

- **Jekyll highlighter**: `none` (disabled to avoid conflicts)
- **Kramdown syntax_highlighter**: `none` (disabled to avoid conflicts)  
- **AsciiDoc source-highlighter**: `prism` (enabled for AsciiDoc files)
- **PrismJS**: Loaded via Gulp build pipeline

## Supported Languages

Your PrismJS build includes support for many languages including:

- **HCL/Terraform** (`hcl`)
- **JavaScript** (`javascript`, `js`)
- **TypeScript** (`typescript`, `ts`)
- **Python** (`python`, `py`)
- **Ruby** (`ruby`)
- **Go** (`go`)
- **Rust** (`rust`)
- **Java** (`java`)
- **C/C++** (`c`, `cpp`)
- **Shell/Bash** (`bash`, `shell`)
- **YAML** (`yaml`)
- **JSON** (`json`)
- **SQL** (`sql`)
- **CSS** (`css`)
- **SCSS/Sass** (`scss`, `sass`)
- **HTML** (`html`, `markup`)
- **Markdown** (`markdown`)
- **Docker** (`docker`)
- **And many more...**

## AsciiDoc Syntax

For **AsciiDoc files** (`.adoc`), use this syntax:

### Basic Code Block

```
[source,LANGUAGE]
----
your code here
----
```

### Examples

**HCL/Terraform:**

```
[source,hcl]
----
provider "aws" {
  region = "us-west-2"
}

resource "aws_instance" "example" {
  ami           = "ami-12345678"
  instance_type = "t2.micro"
}
----
```

**JavaScript:**
```
[source,javascript]
----
function greet(name) {
  return `Hello, ${name}!`;
}
----
```

**Python:**
```
[source,python]
----
def fibonacci(n):
    if n <= 1:
        return n
    return fibonacci(n-1) + fibonacci(n-2)
----
```

**Shell/Bash:**
```
[source,bash]
----
#!/bin/bash
echo "Building the project..."
npm run build
----
```

## Markdown Syntax

For **Markdown files** (`.md`), use standard fenced code blocks:

```
```hcl
provider "aws" {
  region = "us-west-2"
}
```
```

## Troubleshooting

### Code Not Highlighting

1. **Check language name**: Ensure you're using the correct language identifier (e.g., `hcl` not `terraform`)
2. **Verify syntax**: Make sure you're using the correct AsciiDoc syntax with square brackets and four dashes
3. **Check build**: Run `gulp` to ensure PrismJS files are properly compiled

### Conflicting Highlighters

If you see mangled output like `"aws" ">provider "aws"`, it means multiple syntax highlighters are competing. This has been fixed by:

- Setting Jekyll `highlighter: none`
- Setting Kramdown `syntax_highlighter: none`  
- Keeping only AsciiDoc `source-highlighter=prism`

### Available Languages

To check what languages are available in your PrismJS build, look at the comment at the top of `_vendor/js/prism.js`.

## Testing

To test syntax highlighting:

1. **Build the site**: `bundle exec jekyll build`
2. **Check HTML output**: Look for `<code class="language-LANG" data-lang="LANG">` in generated HTML
3. **Local server**: Run `bundle exec rake jekyll:preview` and check in browser

## Build Process

The syntax highlighting works through this pipeline:

1. **AsciiDoc** → **HTML** (with PrismJS classes)
2. **PrismJS CSS/JS** compiled by **Gulp** → `assets/css/vendor.min.css` & `assets/js/site.min.js`
3. **Jekyll** includes compiled assets in final HTML
4. **Browser** runs PrismJS to highlight code blocks

## Language Aliases

Some languages have multiple valid identifiers:

- **JavaScript**: `javascript`, `js`
- **TypeScript**: `typescript`, `ts`
- **Python**: `python`, `py`
- **Shell**: `bash`, `shell`, `sh`
- **HCL**: `hcl` (Terraform uses HCL)
- **HTML**: `html`, `markup`

Use whichever feels more natural, but `hcl` is recommended for Terraform code.
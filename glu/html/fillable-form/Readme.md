# Fillable form

A registration form on one page. The `<input>`, `<select>` and
`<textarea>` elements of the HTML become form fields of the PDF that
the reader can fill in and save. The file is PDF/UA: each field has a
description for screen readers and its place in the structure tree.

## How it works

Nothing needs to be switched on. The form controls are styled with CSS
like any other box:

```css
input, select, textarea {
  border: .5pt solid #7a9aa5; background-color: #f3f8fa;
  padding: 3pt 5pt; border-radius: 2pt;
}
```

`width` and `height` include the padding and the border.

| HTML | PDF |
| ---- | --- |
| `name="person.first"` | The field `first` in the group `person` |
| `<label>`, `aria-label`, `title` or `placeholder` | The tooltip, which PDF/UA requires |
| `<legend>` of a `<fieldset>` | The tooltip of a group of radio buttons |
| `required`, `readonly`, `maxlength` | The same properties of the field |
| `disabled` | A read-only field that is left out when the form is submitted |
| Check boxes with the same `name` | One field each, here `lunch.friday` and `lunch.saturday` |

The text the reader types is set in the font of the element, so the PDF
has that font as a whole, not only the characters in the document.

With `appearance: none` a control is a box with its value and not a form
field.

The group of radio buttons has a name without a period: macOS Preview
does not save the selected button otherwise.

## Run

```bash
glu fillable-form.html -o out.pdf
```

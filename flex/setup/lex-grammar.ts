// Gramática TextMate mínima para ficheros de flex/lex (.l).
// Shiki no trae una, así que la definimos aquí.
//
// Sigue la estructura del fichero:
//   definiciones  %%  reglas  %%  código de usuario (C)
// y también funciona con fragmentos sueltos de reglas o definiciones.

// Nunca casa: sirve para regiones que llegan hasta el final del bloque.
const NUNCA = '\\b\\B'

// Un patrón de flex: cadenas "…", clases […], escapes \x y cualquier
// otro carácter que no sea un espacio en blanco.
const PATRON = '(?:"(?:[^"\\\\\\n]|\\\\.)*"|\\[(?:\\\\.|[^\\]\\n])*\\]|\\\\.|[^\\s"\\[\\\\])+'

const regex = {
  patterns: [
    { name: 'string.quoted.double.lex', match: '"(?:[^"\\\\\\n]|\\\\.)*"' },
    { name: 'entity.name.tag.lex', match: '<<EOF>>|<[A-Za-z_*][A-Za-z0-9_,]*>' },
    { name: 'variable.other.lex', match: '\\{[A-Za-z_][A-Za-z0-9_-]*\\}' },
    { name: 'constant.numeric.lex', match: '\\{[0-9]+(?:,[0-9]*)?\\}' },
    {
      name: 'constant.character.class.lex',
      match: '\\[(?:\\\\.|[^\\]\\n])*\\]',
    },
    { name: 'constant.character.escape.lex', match: '\\\\.' },
    { name: 'keyword.operator.lex', match: '[*+?|()^$/.]' },
  ],
}

const codigoC = { patterns: [{ include: 'source.c' }] }

const bloqueC = {
  begin: '^(%\\{)',
  end: '^(%\\})',
  beginCaptures: { 1: { name: 'keyword.control.lex' } },
  endCaptures: { 1: { name: 'keyword.control.lex' } },
  contentName: 'meta.embedded.block.c',
  patterns: [{ include: 'source.c' }],
}

const directiva = {
  match: '^(%(?:option|pointer|array|s|x))\\b(.*)$',
  captures: {
    1: { name: 'keyword.control.lex' },
    2: { name: 'support.constant.lex' },
  },
}

const comentario = {
  name: 'comment.block.lex',
  begin: '^/\\*',
  end: '\\*/',
}

// Por convenio, en estas diapositivas los nombres de las definiciones
// van en MAYÚSCULAS (DIGITO, ID, PALABRA...).
const definicion = {
  match: '^([A-Z_][A-Z0-9_]*)([ \\t]+)(.+)$',
  captures: {
    1: { name: 'entity.name.function.lex' },
    3: regex,
  },
}

// Las líneas sangradas son código C (acciones de varias líneas, etc.).
const sangrado = {
  match: '^([ \\t]+)(.*)$',
  captures: { 2: codigoC },
}

const regla = {
  match: `^(${PATRON})([ \\t]*)(.*)$`,
  captures: {
    1: regex,
    3: codigoC,
  },
}

const separador = { name: 'keyword.control.section.lex', match: '^%%' }

const codigoUsuario = {
  begin: '^(%%)',
  end: NUNCA,
  beginCaptures: { 1: { name: 'keyword.control.section.lex' } },
  patterns: [{ include: 'source.c' }],
}

const reglas = {
  begin: '^(%%)',
  end: NUNCA,
  beginCaptures: { 1: { name: 'keyword.control.section.lex' } },
  patterns: [bloqueC, codigoUsuario, sangrado, regla],
}

export default {
  name: 'lex',
  scopeName: 'source.lex',
  aliases: ['flex'],
  embeddedLangs: ['c'],
  patterns: [bloqueC, directiva, comentario, reglas, separador, definicion, sangrado, regla],
}

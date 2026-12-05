import { defineShikiSetup } from '@slidev/types'
import lex from './lex-grammar'

export default defineShikiSetup(() => ({
  // lex lleva C incrustado (acciones y código de usuario), así que se
  // carga junto con la gramática de C, igual que hacen los lenguajes de Shiki.
  langs: {
    lex: async () => [...(await import('@shikijs/langs/c')).default, lex],
    flex: async () => [...(await import('@shikijs/langs/c')).default, lex],
  },
}))

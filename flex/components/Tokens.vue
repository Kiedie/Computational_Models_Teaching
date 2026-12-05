<script setup lang="ts">
// Dibuja cómo parte el escáner la entrada en tokens.
// Cada elemento es [texto, tipo]. El tipo da el color y la etiqueta
// que aparece debajo. Si el tipo es '' el trozo se ignora (gris).
//   <Tokens :t="[['if','CLAVE'],[' ',''],['x1','ID']]" />
// Los espacios se dibujan como ␣, los tabuladores como ⇥ y los saltos de línea como ↵.
import { computed } from 'vue'

const props = withDefaults(defineProps<{
  t: [string, string][]
  size?: 'sm' | 'md' | 'lg'
}>(), { size: 'md' })

const COLORES: Record<string, string> = {
  CLAVE: '#2563eb',
  ID: '#059669',
  NUM: '#d97706',
  ENTERO: '#d97706',
  REAL: '#ea580c',
  OPERADOR: '#9333ea',
  ASIGNACION: '#9333ea',
  RELACION: '#9333ea',
  PUNTUACION: '#64748b',
  PAR: '#64748b',
  PUNTO: '#64748b',
  CADENA: '#db2777',
  EMAIL: '#db2777',
  URL: '#0891b2',
  PALABRA: '#059669',
  ECHO: '#94a3b8',
  ERROR: '#dc2626',
}

function visible(s: string) {
  return s.replace(/ /g, '␣').replace(/\t/g, '⇥').replace(/\n/g, '↵')
}

const piezas = computed(() => props.t.map(([texto, tipo]) => ({
  texto: visible(texto),
  tipo,
  ignorado: tipo === '',
  color: COLORES[tipo] ?? '#475569',
})))
</script>

<template>
  <div class="tokens" :class="`tokens-${size}`">
    <div
      v-for="(p, k) in piezas"
      :key="k"
      class="pieza"
      :class="{ ignorado: p.ignorado }"
      :style="{ '--c': p.color }"
    >
      <span class="texto">{{ p.texto }}</span>
      <span class="tipo">{{ p.ignorado ? '·' : p.tipo }}</span>
    </div>
  </div>
</template>

<style scoped>
.tokens {
  display: flex;
  flex-wrap: wrap;
  align-items: flex-start;
  gap: 0.3rem 0.25rem;
}
.tokens-sm { font-size: 0.8rem; }
.tokens-md { font-size: 1.05rem; }
.tokens-lg { font-size: 1.4rem; }

.pieza {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 0.15rem;
}
.texto {
  font-family: 'Fira Code', ui-monospace, monospace;
  font-weight: 600;
  white-space: pre;
  padding: 0.1em 0.35em;
  border-radius: 0.3em;
  border: 2px solid var(--c);
  background: color-mix(in srgb, var(--c) 12%, white);
  color: #0f172a;
}
.tipo {
  font-size: 0.58em;
  font-weight: 700;
  letter-spacing: 0.03em;
  color: var(--c);
}
.ignorado .texto {
  border: 2px dashed #cbd5e1;
  background: transparent;
  color: #94a3b8;
}
.ignorado .tipo { color: #cbd5e1; }
</style>

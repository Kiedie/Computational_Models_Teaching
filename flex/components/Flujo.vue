<script setup lang="ts">
// Diagrama del proceso: fichero .l → flex → lex.yy.c → gcc → ejecutable.
// Pasos de tipo 'fichero' (caja) y 'herramienta' (flecha con nombre).
withDefaults(defineProps<{
  pasos?: { tipo: 'fichero' | 'herramienta', texto: string, nota?: string }[]
}>(), {
  pasos: () => [
    { tipo: 'fichero', texto: 'ejemplo.l', nota: 'lo escribes tú' },
    { tipo: 'herramienta', texto: 'flex' },
    { tipo: 'fichero', texto: 'lex.yy.c', nota: 'C generado: yylex()' },
    { tipo: 'herramienta', texto: 'gcc' },
    { tipo: 'fichero', texto: 'ejemplo', nota: 'ejecutable' },
  ],
})
</script>

<template>
  <div class="flujo">
    <template v-for="(p, k) in pasos" :key="k">
      <div v-if="p.tipo === 'fichero'" class="fichero">
        <span class="nombre">{{ p.texto }}</span>
        <span v-if="p.nota" class="nota">{{ p.nota }}</span>
      </div>
      <div v-else class="herramienta">
        <span class="hnombre">{{ p.texto }}</span>
        <span class="flecha">⟶</span>
      </div>
    </template>
  </div>
</template>

<style scoped>
.flujo {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.6rem;
  flex-wrap: wrap;
}
.fichero {
  display: flex;
  flex-direction: column;
  align-items: center;
  border: 2px solid #94a3b8;
  border-radius: 0.5rem;
  padding: 0.5rem 0.9rem;
  background: #f8fafc;
  min-width: 7rem;
}
.nombre {
  font-family: 'Fira Code', ui-monospace, monospace;
  font-weight: 700;
  font-size: 1.05rem;
}
.nota {
  font-size: 0.7rem;
  color: #64748b;
}
.herramienta {
  display: flex;
  flex-direction: column;
  align-items: center;
  color: #2563eb;
}
.hnombre {
  font-family: 'Fira Code', ui-monospace, monospace;
  font-weight: 700;
  font-size: 0.85rem;
}
.flecha {
  font-size: 1.6rem;
  line-height: 1;
}
</style>

<script setup lang="ts">
// Diagrama de la parte frontal de un compilador (diapositiva 2 del seminario):
// programa fuente → analizador léxico ⇄ analizador sintáctico → resto.
// El sintáctico pide "dame el siguiente token" y el léxico se lo devuelve.
</script>

<template>
  <div class="frontal">
    <div class="caja fuente">Programa<br>fuente</div>
    <div class="flecha">⟶</div>
    <div class="caja lexico">Analizador<br>léxico</div>
    <div class="dialogo">
      <span class="ida">siguiente token ⟶</span>
      <span class="vuelta">⟵ dame el siguiente token</span>
    </div>
    <div class="caja sintactico">Analizador<br>sintáctico</div>
    <div class="flecha">⟶</div>
    <div class="caja resto">Resto de la<br>parte frontal</div>
  </div>
</template>

<style scoped>
.frontal {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.5rem;
}
.caja {
  border: 2px solid var(--c);
  border-radius: 0.5rem;
  padding: 0.45rem 0.8rem;
  background: color-mix(in srgb, var(--c) 8%, white);
  color: var(--c);
  font-weight: 700;
  font-size: 0.9rem;
  line-height: 1.25;
  text-align: center;
  min-width: 7.5rem;
}
.fuente { --c: #64748b; }
.lexico { --c: #059669; border-width: 3px; }
.sintactico { --c: #2563eb; }
.resto { --c: #64748b; }
.flecha {
  font-size: 1.5rem;
  color: #94a3b8;
}
.dialogo {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 0.35rem;
  font-size: 0.75rem;
  white-space: nowrap;
}
.ida { color: #059669; font-weight: 700; }
.vuelta { color: #2563eb; font-weight: 700; }
</style>

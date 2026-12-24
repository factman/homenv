<script setup lang="ts">
const count = ref(0);
const { data: health } = await useFetch("/api/health");
</script>

<template>
  <main>
    <h1>__PROJECT__</h1>
    <p>Server says: {{ health }}</p>
    <button type="button" @click="count++">Count is {{ count }}</button>
  </main>
</template>

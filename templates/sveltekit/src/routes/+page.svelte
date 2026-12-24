<script>
  let count = $state(0);
</script>

<svelte:head><title>__PROJECT__</title></svelte:head>

<main>
  <h1>__PROJECT__</h1>
  <button type="button" onclick={() => count++}>Count is {count}</button>
</main>

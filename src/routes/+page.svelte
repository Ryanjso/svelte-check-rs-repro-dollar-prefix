<script lang="ts">
  import DollarPropAccess from "$lib/DollarPropAccess.svelte";
  import DollarParamName from "$lib/DollarParamName.svelte";

  const selection = {
    $from: { pos: 0, parent: { textContent: "hello" } },
    $to: { pos: 5, parent: { textContent: "world" } },
  };
</script>

<h1>svelte-check-rs $-prefix bug repro</h1>

<h2>Pattern A: $-prefixed property access</h2>
<DollarPropAccess {selection} />

<h2>Pattern B: $-prefixed callback parameter</h2>
<DollarParamName />

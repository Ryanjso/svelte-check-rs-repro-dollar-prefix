<script lang="ts">
  interface ResolvedPos {
    pos: number;
    parent: { textContent: string };
  }

  interface Selection {
    $from: ResolvedPos;
    $to: ResolvedPos;
  }

  let { selection }: { selection: Selection } = $props();

  function getFromText(): string {
    return selection.$from.parent.textContent;
  }
</script>

<p>{getFromText()}</p>
<p>{selection.$from.pos}</p>
<p>{selection.$to.pos}</p>

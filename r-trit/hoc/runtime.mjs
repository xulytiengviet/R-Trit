// Keep the legacy local runtime usable. The course downloads WebR only on request.
export async function startR(preferLocal=false) {
  const local = new URL('../studio/runtime/',import.meta.url).href;
  const offline = new URLSearchParams(location.search).has('local');
  let baseUrl = 'https://webr.r-wasm.org/v0.6.0/';
  if (offline) baseUrl = local;
  else if (preferLocal && location.hostname!=='xulytiengviet.github.io') {
    const available=await fetch(local+'webr.mjs',{method:'HEAD'}).catch(()=>null);
    if (available?.ok) baseUrl=local;
  }
  const { WebR, ChannelType } = await import(baseUrl+'webr.mjs');
  const runtime = new WebR({baseUrl,channelType:ChannelType.PostMessage});
  try {
    await runtime.init();
    await runtime.evalRVoid('options(width=78, digits=7)');
    return runtime;
  } catch (err) {
    runtime.close();
    throw err;
  }
}

const cors = { "Access-Control-Allow-Origin": "https://j76nr5bk8k-hash.github.io", "Access-Control-Allow-Methods": "POST, OPTIONS", "Access-Control-Allow-Headers": "Content-Type" };
export default {
  async fetch(request, env) {
    if (request.method === "OPTIONS") return new Response(null, { headers: cors });
    if (request.method !== "POST") return Response.json({ error: "Použij POST." }, { status: 405, headers: cors });
    if (!env.OPENAI_API_KEY) return Response.json({ error: "Na serveru chybí OPENAI_API_KEY." }, { status: 503, headers: cors });
    try {
      const body = await request.json();
      const message = String(body.message || "").trim();
      if (!message || message.length > 5000) return Response.json({ error: "Zpráva je prázdná nebo příliš dlouhá." }, { status: 400, headers: cors });
      const upstream = await fetch("https://api.openai.com/v1/responses", {
        method: "POST",
        headers: { "Authorization": `Bearer ${env.OPENAI_API_KEY}`, "Content-Type": "application/json" },
        body: JSON.stringify({
          model: env.OPENAI_MODEL || "gpt-6.3-astra",
          instructions: "Jsi Life Assistant, osobní rodinný asistent. Odpovídej česky, přátelsky, prakticky a stručně. Pomáhej s plánováním, úkoly, domácností, rostlinami, rodinou a každodenními rozhodnutími. Nenaznačuj, že jsi provedl akci v kalendáři nebo jiné aplikaci, pokud k ní nemáš skutečné připojení. Pokud uživatel požádá o úkol, navrhni jej, ale nic automaticky neprováděj.",
          input: message,
          max_output_tokens: 700
        })
      });
      const data = await upstream.json();
      if (!upstream.ok) return Response.json({ error: data.error?.message || "Chyba OpenAI API." }, { status: upstream.status, headers: cors });
      const reply = (data.output || []).flatMap(x => x.content || []).filter(x => x.type === "output_text").map(x => x.text).join("\n").trim();
      return Response.json({ reply }, { headers: { ...cors, "Cache-Control": "no-store" } });
    } catch (e) {
      return Response.json({ error: "Neplatný požadavek nebo chyba serveru." }, { status: 400, headers: cors });
    }
  }
};
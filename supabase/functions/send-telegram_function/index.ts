import { serve } from "https://deno.land/std/http/server.ts";

serve(async (req) => {
  const body = await req.text();   // 👈 read raw first
  console.log("RAW BODY:", body);

  let message = "NO MESSAGE";

  try {
    const parsed = JSON.parse(body);
    message = parsed.message;
  } catch (e) {
    console.log("JSON parse error:", e);
  }

  const BOT_TOKEN = Deno.env.get("TELEGRAM_BOT_TOKEN");
  const CHAT_ID = Deno.env.get("TELEGRAM_CHAT_ID");
  if (!BOT_TOKEN || !CHAT_ID) {
    console.error("TELEGRAM_BOT_TOKEN or TELEGRAM_CHAT_ID is not set");
    return new Response("Not configured", { status: 500 });
  }
  const url = `https://api.telegram.org/bot${BOT_TOKEN}/sendMessage`;

  await fetch(url, {
    method: "POST",
    headers: {"Content-Type": "application/json"},
    body: JSON.stringify({
      chat_id: CHAT_ID,
      text: message,
    }),
  });

  return new Response("OK");
});

import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function json(data: unknown, status = 200): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function getSecretKey(): string {
  const secretKeysJson = Deno.env.get("SUPABASE_SECRET_KEYS");
  if (secretKeysJson) {
    try {
      const parsed = JSON.parse(secretKeysJson) as Record<string, string>;
      if (parsed["default"]) return parsed["default"];
    } catch {
      // fall through
    }
  }
  const legacy = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (legacy) return legacy;
  throw new Error("Missing SUPABASE_SECRET_KEYS / SUPABASE_SERVICE_ROLE_KEY");
}

function getPublishableKey(): string {
  const pubKeysJson = Deno.env.get("SUPABASE_PUBLISHABLE_KEYS");
  if (pubKeysJson) {
    try {
      const parsed = JSON.parse(pubKeysJson) as Record<string, string>;
      if (parsed["default"]) return parsed["default"];
    } catch {
      // fall through
    }
  }
  const legacy = Deno.env.get("SUPABASE_ANON_KEY");
  if (legacy) return legacy;
  throw new Error("Missing SUPABASE_PUBLISHABLE_KEYS / SUPABASE_ANON_KEY");
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "POST") {
    return json({ code: "method_not_allowed", message: "Use POST" }, 405);
  }

  const authHeader = req.headers.get("Authorization") ?? "";
  if (!authHeader.startsWith("Bearer ")) {
    return json({ code: "unauthorized", message: "Missing bearer token" }, 401);
  }
  const jwt = authHeader.slice(7).trim();
  if (!jwt) {
    return json({ code: "unauthorized", message: "Empty bearer token" }, 401);
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  if (!supabaseUrl) {
    return json({ code: "server_error", message: "Missing SUPABASE_URL" }, 500);
  }

  const userClient = createClient(supabaseUrl, getPublishableKey(), {
    global: { headers: { Authorization: `Bearer ${jwt}` } },
    auth: { persistSession: false },
  });

  const { data: userData, error: userErr } = await userClient.auth.getUser(jwt);
  if (userErr || !userData?.user) {
    return json({ code: "unauthorized", message: "Invalid session" }, 401);
  }
  const uid = userData.user.id;

  const admin = createClient(supabaseUrl, getSecretKey(), {
    auth: { persistSession: false },
  });

  // Delete all storage objects under proofs/${uid}/
  try {
    const limit = 100;
    for (let i = 0; i < 100; i++) {
      const { data: files, error: listErr } = await admin.storage
        .from("proofs")
        .list(uid, { limit, offset: 0 });
      if (listErr || !files || files.length === 0) break;
      const paths = files.map((f) => `${uid}/${f.name}`);
      await admin.storage.from("proofs").remove(paths);
      if (files.length < limit) break;
    }
  } catch (err) {
    console.error("Storage cleanup error:", err);
  }

  const { error: delErr } = await admin.auth.admin.deleteUser(uid);
  if (delErr) {
    console.error("deleteUser error:", delErr);
    return json({ code: "delete_failed", message: delErr.message }, 500);
  }

  return json({ ok: true });
});

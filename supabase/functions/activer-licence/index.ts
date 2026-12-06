// PharmaGest — activation d'une licence (Supabase Edge Function, Deno).
//
// Vérifie la clé dans public.licences, la lie à la pharmacie à la première
// activation, puis renvoie un JETON SIGNÉ (Ed25519) que l'application
// vérifie hors ligne avec la clé publique (--dart-define=LICENCE_CLE_PUBLIQUE).
//
// Secrets (jamais dans l'application) :
//   supabase secrets set LICENCE_CLE_PRIVEE_JWK='{"kty":"OKP",...}'
// (généré par : dart run tool/licence_cles.dart paire)
// SUPABASE_URL et SUPABASE_SERVICE_ROLE_KEY sont fournis par Supabase.
//
// Déploiement : supabase functions deploy activer-licence --no-verify-jwt
//
// Réponse toujours HTTP 200 : { "jeton": "…" } ou { "erreur": "inconnue" |
// "deja_utilisee" | "desactivee" | "expiree" | "requete" }.

import { createClient } from "jsr:@supabase/supabase-js@2";

const FORMAT_CLE = /^PHG-[A-HJ-NP-Z2-9]{4}-[A-HJ-NP-Z2-9]{4}-[A-HJ-NP-Z2-9]{4}$/;
const entetes = {
  "Content-Type": "application/json",
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

const repondre = (corps: Record<string, unknown>) =>
  new Response(JSON.stringify(corps), { status: 200, headers: entetes });

function base64Url(octets: Uint8Array): string {
  let s = "";
  for (const o of octets) s += String.fromCharCode(o);
  return btoa(s).replaceAll("+", "-").replaceAll("/", "_").replaceAll("=", "");
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: entetes });

  let cle: string, pharmacieId: string, appareilId: string;
  try {
    const corps = await req.json();
    cle = String(corps.cle ?? "");
    pharmacieId = String(corps.pharmacie_id ?? "");
    appareilId = String(corps.appareil_id ?? "");
  } catch {
    return repondre({ erreur: "requete" });
  }
  if (!FORMAT_CLE.test(cle) || pharmacieId.length < 8) {
    return repondre({ erreur: "inconnue" });
  }

  const admin = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
  );
  const { data: licence, error } = await admin
    .from("licences")
    .select("*")
    .eq("cle", cle)
    .maybeSingle();
  if (error) throw error;
  if (!licence) return repondre({ erreur: "inconnue" });
  if (!licence.active) return repondre({ erreur: "desactivee" });
  if (licence.expire_le && new Date(licence.expire_le) < new Date()) {
    return repondre({ erreur: "expiree" });
  }
  if (licence.pharmacie_id && licence.pharmacie_id !== pharmacieId) {
    return repondre({ erreur: "deja_utilisee" });
  }
  if (!licence.pharmacie_id) {
    // Liaison atomique : seule la première pharmacie gagne.
    const { data: liee, error: e2 } = await admin
      .from("licences")
      .update({
        pharmacie_id: pharmacieId,
        appareil_id: appareilId,
        activee_le: new Date().toISOString(),
      })
      .eq("cle", cle)
      .is("pharmacie_id", null)
      .select("cle");
    if (e2) throw e2;
    if (!liee || liee.length === 0) return repondre({ erreur: "deja_utilisee" });
  }

  const contenu = new TextEncoder().encode(
    JSON.stringify({
      v: 1,
      cle,
      pharmacie: pharmacieId,
      emise: new Date().toISOString(),
      expire: licence.expire_le ? new Date(licence.expire_le).toISOString() : null,
    }),
  );
  const clePrivee = await crypto.subtle.importKey(
    "jwk",
    JSON.parse(Deno.env.get("LICENCE_CLE_PRIVEE_JWK")!),
    { name: "Ed25519" },
    false,
    ["sign"],
  );
  const signature = new Uint8Array(
    await crypto.subtle.sign("Ed25519", clePrivee, contenu),
  );
  return repondre({ jeton: `${base64Url(contenu)}.${base64Url(signature)}` });
});

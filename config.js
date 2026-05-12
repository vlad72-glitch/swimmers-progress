// ─────────────────────────────────────────────────────────────
//  Swimmers Progress — connection settings
//
//  Paste your Supabase project's URL and "anon public" key below.
//  Find them in Supabase:  Project Settings → API
//    • "Project URL"      → goes in `url`
//    • "anon" / "public"  → goes in `anonKey`   (the long one labelled anon/public,
//                                                NOT the service_role key)
//
//  The anon key is meant to live in the browser — it's safe to commit and host.
//  Your data is protected by the database's Row Level Security rules
//  (set up by supabase-schema.sql): anyone can read, only logged-in coaches can change.
// ─────────────────────────────────────────────────────────────
window.SWIM_CONFIG = {
  url:     "https://onbzrjxqhparrzotcqma.supabase.co",
  anonKey: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9uYnpyanhxaHBhcnJ6b3RjcW1hIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzg1ODcyNTksImV4cCI6MjA5NDE2MzI1OX0.Bn9ZNjkeS2GOERXu09SRL3tFJRixdwKAftin-OE6CBs"
};

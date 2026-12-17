# Test de connexion Supabase (lecture seule)
K=sb_publishable_c40YYKEoAdZY9njIWNbdOg_ON9qRkLr
U=https://ryxgvllnstcgcmqtyjev.supabase.co/rest/v1
curl -sS -w '\nHTTP %{http_code}\n' -H "apikey: $K" "$U/posts?select=*,commentaires(texte)&limit=1"

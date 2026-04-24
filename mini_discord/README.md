# MiniDiscor

**TODO: Add description**

## Installation

If [available in Hex](https://hex.pm/docs/publish), the package can be installed
by adding `mini_discor` to your list of dependencies in `mix.exs`:

```elixir
def deps do
  [
    {:mini_discor, "~> 0.1.0"}
  ]
end
```

Documentation can be generated with [ExDoc](https://github.com/elixir-lang/ex_doc)
and published on [HexDocs](https://hexdocs.pm). Once published, the docs can
be found at <https://hexdocs.pm/mini_discor>.

## Questions frequentes (Q&R)

### Q1. Pourquoi utilise-t-on `Process.monitor/1` dans `handle_call({:rejoindre, ...})` ?

On utilise `Process.monitor/1` pour surveiller la vie du client qui rejoint le salon.
Si son processus s'arrete, le salon recoit un message `{:DOWN, ...}` et sait qu'il doit le retirer.
Cela evite de garder des clients "fantomes" dans la liste des participants.

### Q2. Que se passe-t-il si on n'implemente pas `handle_info({:DOWN, ...})` ?

Sans cette fonction, le salon recoit bien les `{:DOWN, ...}` mais ne traite pas la deconnexion correctement.
Le resultat, c'est une liste de clients qui peut rester sale avec des pid deja morts.
Selon le code, cela peut aussi provoquer des erreurs ou des comportements instables.

### Q3. Quelle est la difference entre `handle_call` et `handle_cast` ? Pourquoi `broadcast` est un cast ?

`handle_call` est synchrone: l'appelant attend une reponse du serveur.
`handle_cast` est asynchrone: on envoie une demande et on continue sans attendre.
`broadcast` est donc un cast, car on veut diffuser vite, sans bloquer le client.

### 2-4. Le salon redemarre-t-il apres le kill ? Pourquoi ?

Oui, le salon redemarre apres un kill, car il est lance sous un superviseur dynamique.
Avec la strategie `:one_for_one`, seul le process du salon tombe puis est relance avec un nouveau pid.
Le service repart, mais son etat en memoire (liste des clients) peut etre reinitialise.

### 2-5. Quelle est la difference entre `:one_for_one` et `:one_for_all` ?

`:one_for_one` redemarre uniquement l'enfant qui a plante, sans toucher aux autres processus.
`:one_for_all` redemarre tous les enfants du meme superviseur si un seul enfant plante.
Le premier isole mieux les pannes, le second garde un groupe de processus toujours synchronise.


# Email Normaliser

A server-side Google Tag Manager variable from Duga Digital.

## How it works

The variable takes an email address and returns it ready for hashing and matching:

- trims spaces and lowercases it
- removes dots from the part before the `@` for `gmail.com` and `googlemail.com` addresses
- returns values that are already SHA-256 hashes, and empty values, as they are

## Setup

1. Create a variable from this template.
2. In **Email address**, enter the variable holding the raw email, for example `user_data.email_address` from the event data.
3. Use this variable wherever the email is hashed or sent, so every tag uses the same normalised value.

## Licence

Apache 2.0. See [LICENSE](LICENSE).

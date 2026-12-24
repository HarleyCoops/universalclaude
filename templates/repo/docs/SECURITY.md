# Security and threat model

Document what this project defends against, and what it does not. Without this, a review tends to treat every theoretical risk as in scope.

## Assets

What must stay confidential, intact, or available?

-

## Who can do what

- Unauthenticated users:
- Signed-in users:
- Admins or operators:
- Other services:

## Trust boundaries

- What input is untrusted? Browser, webhook, file upload, model output, another internal service?
- Where does authentication happen?
- Where do secrets live, and who is allowed to read them?

## In scope

Threats this project is expected to resist:

-

## Out of scope

Threats this project explicitly does not try to stop, and why:

-

## Required controls

- Input handling:
- Auth and session rules:
- Logging rules: what must never be logged
- Dependency and secret rules:

## How to use this file

Apply the controls this threat model requires. Do not add restrictions it does not ask for, and do not skip a control it does ask for. If a change crosses a trust boundary that is not described here, stop and update this file with the decision.

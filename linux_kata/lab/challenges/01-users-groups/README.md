# Users and groups: onboarding and offboarding

**Scenario:** You are the admin of `cloud-vm-01`. A new dev team is starting,
one employee has left, and a contractor's access has to be suspended.
HR sent you this ticket:

> **TICKET-4711: team changes**
>
> 1. Create two groups: `developers` and `ops`.
> 2. Create user **alice**:
>    - home directory `/home/alice`, login shell `/bin/bash`
>    - full name (comment/GECOS) `Alice Andersson`
>    - member of `developers`
> 3. Create user **bob**:
>    - home directory, shell `/bin/bash`
>    - member of **both** `developers` and `ops`
>    - bob is on call, so he also needs admin rights: add him to the `sudo` group
> 4. **carol** already exists and is in the `support` group. Add her to `ops`
>    **without removing her from `support`**.
> 5. **olduser** has left the company. Delete the account **and** the home directory.
> 6. **contractor**'s contract is paused. **Lock** the account (do not delete it,
>    the files must stay).
> 7. The group `legacy` is no longer used. Delete it.
> 8. Set alice's password to `Welcome2024!` and force her to change it at
>    first login (expire the password).

Write nothing to `~/answers` for this one. The checker inspects the system.

When you are done, run:

```bash
kata check 01
```

Need help? `kata learn 01` explains every command you need.
`kata hint 01` gives hints.

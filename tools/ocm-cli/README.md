# OCM CLI

This is the first OCM development tool. It validates the structure and safety declarations of an extracted OCM module directory.

## Run

~~~bash
cargo run -p ocm -- validate modules/examples/minimal-desktop
cargo run -p ocm -- inspect modules/examples/minimal-desktop
cargo test --workspace
~~~

This version does not install modules, change KDE settings, execute module content, read .ocm ZIP archives, or verify publisher signatures. Those features must not be added until the setting schemas, backup model, and rollback behavior are implemented and tested.

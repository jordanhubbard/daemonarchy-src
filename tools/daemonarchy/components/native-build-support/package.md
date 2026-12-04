# Native native-build-support unit package

### Requirement: Preserve exact original-source unit ownership

The native package SHALL contain only this unit's declared runtime or
source/build outputs, with the exact selected ABI/version dependency edges,
original source license, Component lock and source/resolved BOM evidence.
External bootstrap inputs SHALL retain their observed external origin and
unknown source-build provenance. No compiler SDK or release admission follows
from capturing or packaging those bytes.

#### Scenario: Verify the selected native unit

- **WHEN** the current retained lifecycle admits the selected products and the
  native package owner constructs and independently inspects each archive
- **THEN** every payload has one declared owner and its original-source, ABI,
  dependency and evidence identities match the reviewed variant
- **AND** changed inputs, missing files, foreign ABI edges or incomplete
  evidence refuse acceptance

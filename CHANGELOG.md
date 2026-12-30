# Changelog

## [4.0.0-beta.5](https://github.com/open-feature/flagd-testbed/compare/v4.0.0-beta.4...v4.0.0-beta.5) (2026-12-30)


### 🐛 Bug Fixes

* **launchpad:** do not lose a flag update listener in /change ([#483](https://github.com/open-feature/flagd-testbed/issues/483)) ([b709dfe](https://github.com/open-feature/flagd-testbed/commit/b709dfe26846fe34b8d4bc1a49a80a765c09838c))


### 🧹 Chore

* **deps:** update googleapis/release-please-action action to v5.0.4 ([#475](https://github.com/open-feature/flagd-testbed/issues/475)) ([b32a56f](https://github.com/open-feature/flagd-testbed/commit/b32a56f1b9dae30892894e31ca6bdddcd40f7310))

## [4.0.0-beta.4](https://github.com/open-feature/flagd-testbed/compare/v4.0.0-beta.3...v4.0.0-beta.4) (2026-12-24)


### `resolve` targeting operator

This release adds support for `resolve`, a terminal targeting operator: wherever a rule would return a variant name, it can return `resolve` instead, ending evaluation with that variant plus a custom reason and metadata ([ADR](https://github.com/open-feature/flagd/blob/main/docs/architecture-decisions/targeting-variant-metadata.md)).

Currently every rule-driven result reports `TARGETING_MATCH`, so consumers can't tell which branch of a rule fired, or why. With `resolve`, each branch can say so, e.g. reason `BETA_TESTER` with `details: "internal beta list"`.

> [!IMPORTANT]
> Upgrade flagd and all in-process providers before using `resolve` in flag configurations. Older versions don't support it, and fail to evaluate flags that use it.

See [flagd/#2090](https://github.com/open-feature/flagd/issues/2090) for the supported versions.

### ✨ New Features

* **evaluator:** cover fractional shorthand with an empty targeting key ([#470](https://github.com/open-feature/flagd-testbed/issues/470)) ([77aa1ee](https://github.com/open-feature/flagd-testbed/commit/77aa1eebb6e6baa7c2499b36e803d84135b896ad))
* run the testbed on flagd v0.20.0 ([#478](https://github.com/open-feature/flagd-testbed/issues/478)) ([f2aa717](https://github.com/open-feature/flagd-testbed/commit/f2aa71721f3d2137f595c77f8bb72aeb54acecf1))

## [4.0.0-beta.3](https://github.com/open-feature/flagd-testbed/compare/v4.0.0-beta.2...v4.0.0-beta.3) (2026-12-09)


### ✨ New Features

* expose the evaluator Gherkin features and flags to Go ([#472](https://github.com/open-feature/flagd-testbed/issues/472)) ([b125a71](https://github.com/open-feature/flagd-testbed/commit/b125a71ae3b454015dd3cbca70b04482c3ec3a41))

## [4.0.0-beta.2](https://github.com/open-feature/flagd-testbed/compare/v4.0.0-beta.1...v4.0.0-beta.2) (2026-12-01)


### 🐛 Bug Fixes

* **tck-extensions:** finish renaming [@caching](https://github.com/caching) to [@flagd-caching](https://github.com/flagd-caching) ([#466](https://github.com/open-feature/flagd-testbed/issues/466)) ([001c9cb](https://github.com/open-feature/flagd-testbed/commit/001c9cbef7f44a3e3b560376c357054c6cd3b25f))

## [4.0.0-beta.1](https://github.com/open-feature/flagd-testbed/compare/v3.12.0...v4.0.0-beta.1) (2026-12-01)


### ⚠ BREAKING CHANGES

* the flagd scenarios as Provider TCK extensions, replacing gherkin/ ([#445](https://github.com/open-feature/flagd-testbed/issues/445))

### ✨ New Features

* **launchpad:** make /start restore the baseline instead of restarting flagd ([#396](https://github.com/open-feature/flagd-testbed/issues/396)) ([0075eba](https://github.com/open-feature/flagd-testbed/commit/0075ebacd19e16f2873a9729761f0c54516d8c05))
* ship the testbed assets as one Go module ([#397](https://github.com/open-feature/flagd-testbed/issues/397)) ([755a350](https://github.com/open-feature/flagd-testbed/commit/755a35048acaff62d74efa92689dbd79de8cd206))
* the flagd scenarios as Provider TCK extensions, replacing gherkin/ ([#445](https://github.com/open-feature/flagd-testbed/issues/445)) ([8996bc7](https://github.com/open-feature/flagd-testbed/commit/8996bc71400259beb6dfda1bd29299fbf3a58397))


### 🧹 Chore

* **deps:** update actions/setup-go action to v5.6.0 ([#465](https://github.com/open-feature/flagd-testbed/issues/465)) ([05adc43](https://github.com/open-feature/flagd-testbed/commit/05adc437924104e64e0982c39ea46cef214ccaff))

## [3.12.0](https://github.com/open-feature/flagd-testbed/compare/v3.11.0...v3.12.0) (2026-12-01)


### 🐛 Bug Fixes

* **evaluator:** assert the error code for fractional-nested-var with an unknown variant ([#461](https://github.com/open-feature/flagd-testbed/issues/461)) ([72bd66e](https://github.com/open-feature/flagd-testbed/commit/72bd66e613c0e205439e1b9ddf70c3596bbfce53))


### ✨ New Features

* add flag set metadata change event scenarios ([#454](https://github.com/open-feature/flagd-testbed/issues/454)) ([dab0a73](https://github.com/open-feature/flagd-testbed/commit/dab0a73f14a7c2b6c14db040d6a03e99ed9c961b))
* add fractional float cases at the int64/uint64 boundaries ([#456](https://github.com/open-feature/flagd-testbed/issues/456)) ([86f92f2](https://github.com/open-feature/flagd-testbed/commit/86f92f2d07a9b50b79746cb457b92b26234a6d11))
* add resolve operator scenarios ([#448](https://github.com/open-feature/flagd-testbed/issues/448)) ([36c7e72](https://github.com/open-feature/flagd-testbed/commit/36c7e72ce322af824374ae202be4cab5df169a97))
* assert unchanged flags are not part of the change event payload ([#455](https://github.com/open-feature/flagd-testbed/issues/455)) ([1ad32ee](https://github.com/open-feature/flagd-testbed/commit/1ad32ee2a1739cde19dc1cc2e949314a62f2c36e))
* **evaluator:** add coverage for arithmetic and computed-negative fractional weights ([#460](https://github.com/open-feature/flagd-testbed/issues/460)) ([5661722](https://github.com/open-feature/flagd-testbed/commit/566172295ad22320af80a2462e895c708a26301f))
* **evaluator:** add smoke tests for standard JSON Logic operators ([#458](https://github.com/open-feature/flagd-testbed/issues/458)) ([f15c97d](https://github.com/open-feature/flagd-testbed/commit/f15c97d58820a657fe36e67c49f11a0df5f700b2))
* fractional shorthand with missing targeting key ([#446](https://github.com/open-feature/flagd-testbed/issues/446)) ([f371b63](https://github.com/open-feature/flagd-testbed/commit/f371b63b79e73528c7c9065f5b6f337b0022ec65))
* null resolve variants, free-form reasons, and forgery scenarios ([#457](https://github.com/open-feature/flagd-testbed/issues/457)) ([833c05c](https://github.com/open-feature/flagd-testbed/commit/833c05c19753d1b8126e31528e0e8cc9e89415ae))
* **targeting:** add single-clause if scenario ([#453](https://github.com/open-feature/flagd-testbed/issues/453)) ([94810ef](https://github.com/open-feature/flagd-testbed/commit/94810ef31c138d2afbf599473279c9cd58c99cd7))


### 🧹 Chore

* **deps:** update ghcr.io/open-feature/flagd docker tag to v0.18.2 ([#443](https://github.com/open-feature/flagd-testbed/issues/443)) ([6fe469d](https://github.com/open-feature/flagd-testbed/commit/6fe469d983b46dff17364a4ec691fa5af2631e5f))
* **deps:** update ghcr.io/open-feature/flagd docker tag to v0.19.0 ([#451](https://github.com/open-feature/flagd-testbed/issues/451)) ([7690b54](https://github.com/open-feature/flagd-testbed/commit/7690b5485760314d33b0e505754c1d1788fc3dd6))

## [3.11.0](https://github.com/open-feature/flagd-testbed/compare/v3.10.4...v3.11.0) (2026-10-28)


### ✨ New Features

* add additional fractional composition tests ([#436](https://github.com/open-feature/flagd-testbed/issues/436)) ([805ba2b](https://github.com/open-feature/flagd-testbed/commit/805ba2b70f82fa967d7f9178a3a25e1a17640867))
* enable strict numeric range, bump flagd to v0.18.1 ([#441](https://github.com/open-feature/flagd-testbed/issues/441)) ([d80e2a4](https://github.com/open-feature/flagd-testbed/commit/d80e2a495979c25d1aacace20b821cf64075c2f6))
* flags and scenarios for numeric precision ([#392](https://github.com/open-feature/flagd-testbed/issues/392)) ([3d0c18a](https://github.com/open-feature/flagd-testbed/commit/3d0c18a867e43c3a6a5d17de7269df2de300d250))


### 🧹 Chore

* **deps:** update envoyproxy/envoy docker tag to v1.40 ([#438](https://github.com/open-feature/flagd-testbed/issues/438)) ([b578ee3](https://github.com/open-feature/flagd-testbed/commit/b578ee37508a62c02bf85f9dd39e22e656658cb0))
* **deps:** update ghcr.io/open-feature/flagd docker tag to v0.18.1 ([#442](https://github.com/open-feature/flagd-testbed/issues/442)) ([7308f9b](https://github.com/open-feature/flagd-testbed/commit/7308f9b1bf722716edd1c19f7ea5681d8a414c27))

## [3.10.4](https://github.com/open-feature/flagd-testbed/compare/v3.10.3...v3.10.4) (2026-10-15)

> [!WARNING]
> The flagd image now implements fractional v3; RPC suites must exclude `@fractional-v2` instead of `@fractional-v3`.


### 🧹 Chore

* **deps:** update ghcr.io/open-feature/flagd docker tag to v0.18.0 ([#433](https://github.com/open-feature/flagd-testbed/issues/433)) ([a67133f](https://github.com/open-feature/flagd-testbed/commit/a67133f14ed929bbb71676aafd281c54334e9fa7))

## [3.10.3](https://github.com/open-feature/flagd-testbed/compare/v3.10.2...v3.10.3) (2026-09-26)


### 🧹 Chore

* **deps:** update ghcr.io/open-feature/flagd docker tag to v0.17.0 ([#425](https://github.com/open-feature/flagd-testbed/issues/425)) ([e77ced0](https://github.com/open-feature/flagd-testbed/commit/e77ced0d7e18a4ecf0dab6712d2efe7634bd08f5))
* standardize/update release please config ([#423](https://github.com/open-feature/flagd-testbed/issues/423)) ([1412f09](https://github.com/open-feature/flagd-testbed/commit/1412f09f46764384a166c9420017de0d16fadcef))

## [3.10.2](https://github.com/open-feature/flagd-testbed/compare/v3.10.1...v3.10.2) (2026-09-25)


### 🐛 Bug Fixes

* add SANs to the generated TLS server certificate ([#421](https://github.com/open-feature/flagd-testbed/issues/421)) ([aafeefc](https://github.com/open-feature/flagd-testbed/commit/aafeefc9eb8818d283110ed35793db519c4eec35))


### 🧹 Chore

* **deps:** update actions/checkout action to v4.4.0 ([#404](https://github.com/open-feature/flagd-testbed/issues/404)) ([5022ee2](https://github.com/open-feature/flagd-testbed/commit/5022ee277b3822abaef395885ec297f3edd99f84))
* **deps:** update actions/checkout action to v5.1.0 ([#406](https://github.com/open-feature/flagd-testbed/issues/406)) ([0647f85](https://github.com/open-feature/flagd-testbed/commit/0647f857e20d831a597dcd5d9be9ce3b00679ec1))
* **deps:** update actions/setup-node action to v4.4.0 ([#407](https://github.com/open-feature/flagd-testbed/issues/407)) ([8d2ebe1](https://github.com/open-feature/flagd-testbed/commit/8d2ebe1304f94a8bd2cc4a0eb5313591f0ab867b))
* **deps:** update amannn/action-semantic-pull-request action to v5.5.3 ([#408](https://github.com/open-feature/flagd-testbed/issues/408)) ([05e34e7](https://github.com/open-feature/flagd-testbed/commit/05e34e74f14d95016ac7224a59bcb74c2530a0dc))
* **deps:** update busybox docker tag to v1.38 ([#409](https://github.com/open-feature/flagd-testbed/issues/409)) ([b2e594a](https://github.com/open-feature/flagd-testbed/commit/b2e594ac9fb186637b636dfba357422f7ae769c5))
* **deps:** update docker/build-push-action action to v6.19.2 ([#411](https://github.com/open-feature/flagd-testbed/issues/411)) ([4760ec3](https://github.com/open-feature/flagd-testbed/commit/4760ec35013596ef669223e35a898cfb0aa8084c))
* **deps:** update docker/login-action action to v3.7.0 ([#412](https://github.com/open-feature/flagd-testbed/issues/412)) ([22bbec1](https://github.com/open-feature/flagd-testbed/commit/22bbec180f74ddba8abe80574f3667442ef9538d))
* **deps:** update docker/setup-buildx-action action to v3.12.0 ([#413](https://github.com/open-feature/flagd-testbed/issues/413)) ([1400b1f](https://github.com/open-feature/flagd-testbed/commit/1400b1f0c133d49140c3f144e0f509d23d3460ae))
* **deps:** update docker/setup-qemu-action action to v3.7.0 ([#414](https://github.com/open-feature/flagd-testbed/issues/414)) ([b4fbfcc](https://github.com/open-feature/flagd-testbed/commit/b4fbfccbf44ec18c967cae8cc25cf92d0689c9b1))
* **deps:** update envoyproxy/envoy docker tag to v1.39 ([#415](https://github.com/open-feature/flagd-testbed/issues/415)) ([4b4f858](https://github.com/open-feature/flagd-testbed/commit/4b4f85814bc3e0f164decb892aab69fea0f62bce))
* **deps:** update ghcr.io/open-feature/flagd docker tag to v0.16.3 ([#403](https://github.com/open-feature/flagd-testbed/issues/403)) ([2146012](https://github.com/open-feature/flagd-testbed/commit/2146012ec3c662dba2f8ad0ca2b7cb37b3edbe84))
* **deps:** update golang docker tag to v1.25 ([#416](https://github.com/open-feature/flagd-testbed/issues/416)) ([b0beeda](https://github.com/open-feature/flagd-testbed/commit/b0beeda499c032d5933c8d1cbf159036103388c7))
* **deps:** update golang docker tag to v1.27 ([#422](https://github.com/open-feature/flagd-testbed/issues/422)) ([ac207ce](https://github.com/open-feature/flagd-testbed/commit/ac207ce73c89262a9829cae04a718e0f96ebe732))
* **deps:** update marocchino/sticky-pull-request-comment action to v2.9.4 ([#418](https://github.com/open-feature/flagd-testbed/issues/418)) ([bfc6d7b](https://github.com/open-feature/flagd-testbed/commit/bfc6d7b32240f703da0c002834f8726920054e8f))
* **deps:** update module github.com/fsnotify/fsnotify to v1.10.1 ([#419](https://github.com/open-feature/flagd-testbed/issues/419)) ([f3f1779](https://github.com/open-feature/flagd-testbed/commit/f3f1779adb4e57b532b47d827d05936b792aa3a7))

## [3.10.1](https://github.com/open-feature/flagd-testbed/compare/v3.10.0...v3.10.1) (2026-08-19)


### 🐛 Bug Fixes

* increase simulated downtime ([#390](https://github.com/open-feature/flagd-testbed/issues/390)) ([218aa94](https://github.com/open-feature/flagd-testbed/commit/218aa94cf6ebc651c02fdff139218b60f2c68a5e))

## [3.10.0](https://github.com/open-feature/flagd-testbed/compare/v3.9.0...v3.10.0) (2026-08-18)


### ✨ New Features

* assert no error event during ready -&gt; stale -&gt; ready ([#386](https://github.com/open-feature/flagd-testbed/issues/386)) ([a29d916](https://github.com/open-feature/flagd-testbed/commit/a29d916ae873b64ff7dacc8fc15f67e94310cd56))

## [3.9.0](https://github.com/open-feature/flagd-testbed/compare/v3.8.2...v3.9.0) (2026-07-30)


### ✨ New Features

* Update gherkin suite to test non-string attributes in fractional ([#380](https://github.com/open-feature/flagd-testbed/issues/380)) ([197a3c0](https://github.com/open-feature/flagd-testbed/commit/197a3c0e5c38b350729d62bda9cbd3a779065e7e))

## [3.8.2](https://github.com/open-feature/flagd-testbed/compare/v3.8.1...v3.8.2) (2026-07-24)


### 🐛 Bug Fixes

* run testbed image as root to support bind-mounted /flags ([#383](https://github.com/open-feature/flagd-testbed/issues/383)) ([270b24f](https://github.com/open-feature/flagd-testbed/commit/270b24fa5f589f33990a6e47fb647977129b1ed1))

## [3.8.1](https://github.com/open-feature/flagd-testbed/compare/v3.8.0...v3.8.1) (2026-07-24)


### 🐛 Bug Fixes

* minor security hardening ([#381](https://github.com/open-feature/flagd-testbed/issues/381)) ([43f8cd2](https://github.com/open-feature/flagd-testbed/commit/43f8cd2b0641baba0f0a318705b5884ddd07dbee))

## [3.8.0](https://github.com/open-feature/flagd-testbed/compare/v3.7.0...v3.8.0) (2026-06-01)


### ✨ New Features

* add disabled flag evaluation test scenarios ([#376](https://github.com/open-feature/flagd-testbed/issues/376)) ([b771775](https://github.com/open-feature/flagd-testbed/commit/b771775114f2ef35a571239e1294faeeb8aebf5e))

## [3.7.0](https://github.com/open-feature/flagd-testbed/compare/v3.6.2...v3.7.0) (2026-04-30)


### ✨ New Features

* latest flagd ([#372](https://github.com/open-feature/flagd-testbed/issues/372)) ([4b325bb](https://github.com/open-feature/flagd-testbed/commit/4b325bb0e2fef9095c12fcef7863d0d7578637bb))

## [3.6.2](https://github.com/open-feature/flagd-testbed/compare/v3.6.1...v3.6.2) (2026-04-21)


### 🐛 Bug Fixes

* add single fractional tag ([2bc2a98](https://github.com/open-feature/flagd-testbed/commit/2bc2a9822773bdd2345116bd85c342e788445f38))

## [3.6.1](https://github.com/open-feature/flagd-testbed/compare/v3.6.0...v3.6.1) (2026-04-20)


### 🐛 Bug Fixes

* remove if-wrappers from error flags ([#369](https://github.com/open-feature/flagd-testbed/issues/369)) ([e40714e](https://github.com/open-feature/flagd-testbed/commit/e40714ed3a265affc087865357ca56994afb1fd1))

## [3.6.0](https://github.com/open-feature/flagd-testbed/compare/v3.5.0...v3.6.0) (2026-04-13)


### 🐛 Bug Fixes

* add context to single-entry frc ([484ada4](https://github.com/open-feature/flagd-testbed/commit/484ada4dd979f663214c024f3cb601141328a1b5))
* add missing context step to single-entry fractional case ([#364](https://github.com/open-feature/flagd-testbed/issues/364)) ([f469a7c](https://github.com/open-feature/flagd-testbed/commit/f469a7c0c11d677142e5a30f2005812bd30c3fba))
* add testcase with fractional with single entry ([#362](https://github.com/open-feature/flagd-testbed/issues/362)) ([13e1e5b](https://github.com/open-feature/flagd-testbed/commit/13e1e5b7afe6baf121883abdb4c8081a94537eb2))


### ✨ New Features

* add PARSE_ERROR and whitespace tests for evaluator ref ([#361](https://github.com/open-feature/flagd-testbed/issues/361)) ([0707f4b](https://github.com/open-feature/flagd-testbed/commit/0707f4bb026bda52f5bba96461dd6e9cb16e359b))
* **operators:** add follow-up error scenarios for operator null-return behaviour ([#356](https://github.com/open-feature/flagd-testbed/issues/356)) ([0815d19](https://github.com/open-feature/flagd-testbed/commit/0815d197ae0de06b96af3efdc08ea9596f0b21fc))
* **semver:** add edge case scenarios for v-prefix, partial versions, and build metadata ([#341](https://github.com/open-feature/flagd-testbed/issues/341)) ([31afd6e](https://github.com/open-feature/flagd-testbed/commit/31afd6eb4f0dee9e242ed65a6080904ee139acbd))

## [3.5.0](https://github.com/open-feature/flagd-testbed/compare/v3.4.0...v3.5.0) (2026-04-01)


### ✨ New Features

* add [@env-var](https://github.com/env-var) tag to env-var config scenarios ([#359](https://github.com/open-feature/flagd-testbed/issues/359)) ([7fb6fa1](https://github.com/open-feature/flagd-testbed/commit/7fb6fa1139ed1788ecf9d97c4a75a7289c1a7571))
* **operators:** add error return scenarios for custom operator null fallback ([#342](https://github.com/open-feature/flagd-testbed/issues/342)) ([eb3fa72](https://github.com/open-feature/flagd-testbed/commit/eb3fa72025612e7b10d83760cf29e43568520466))
* update flagd ([#360](https://github.com/open-feature/flagd-testbed/issues/360)) ([3ff7923](https://github.com/open-feature/flagd-testbed/commit/3ff792319db711e2c6234c880d684e635683f9f2))

## [3.4.0](https://github.com/open-feature/flagd-testbed/compare/v3.3.0...v3.4.0) (2026-03-30)


### ✨ New Features

* add fractional as condition flag ([#354](https://github.com/open-feature/flagd-testbed/issues/354)) ([fdfac67](https://github.com/open-feature/flagd-testbed/commit/fdfac677c55d2e4b7d4a9551902c43f4bc372393))
* **fractional:** mirror nested fractional scenarios to evaluator gherkin suite ([#357](https://github.com/open-feature/flagd-testbed/issues/357)) ([eaec4d9](https://github.com/open-feature/flagd-testbed/commit/eaec4d928326f609ad233d492b0674c722baf743))

## [3.3.0](https://github.com/open-feature/flagd-testbed/compare/v3.2.0...v3.3.0) (2026-03-20)


### ✨ New Features

* add nested fractional weight assertion ([#352](https://github.com/open-feature/flagd-testbed/issues/352)) ([ab939e6](https://github.com/open-feature/flagd-testbed/commit/ab939e62981a4427fb57cab491cd2fcc3cbdae56))

## [3.2.0](https://github.com/open-feature/flagd-testbed/compare/v3.1.1...v3.2.0) (2026-03-18)


### ✨ New Features

* **fractional:** add nested fractional expression gherkin scenarios ([#345](https://github.com/open-feature/flagd-testbed/issues/345)) ([267a1bf](https://github.com/open-feature/flagd-testbed/commit/267a1bff080340db017d1906a6a3c7336d7b2c32))

## [3.1.1](https://github.com/open-feature/flagd-testbed/compare/v3.1.0...v3.1.1) (2026-03-18)


### 🐛 Bug Fixes

* **evaluator:** add @fractional-v1/[@fractional-v2](https://github.com/fractional-v2) tagged examples to fractional scenarios ([#350](https://github.com/open-feature/flagd-testbed/issues/350)) ([f51f628](https://github.com/open-feature/flagd-testbed/commit/f51f6285c638700cb3bfac505a894a5aa2e19708))


### 📚 Documentation

* add agents.md with repository guidance for AI agents ([#347](https://github.com/open-feature/flagd-testbed/issues/347)) ([a18ff40](https://github.com/open-feature/flagd-testbed/commit/a18ff40f0b5f09468e665ed2e4294480758ffdd5))

## [3.1.0](https://github.com/open-feature/flagd-testbed/compare/v3.0.1...v3.1.0) (2026-03-18)


### ✨ New Features

* add evaluator testkit gherkin features and flag configuration ([#344](https://github.com/open-feature/flagd-testbed/issues/344)) ([327ad6e](https://github.com/open-feature/flagd-testbed/commit/327ad6ef44357d770d4a711d0be55a9f594a8bfe))

## [3.0.1](https://github.com/open-feature/flagd-testbed/compare/v3.0.0...v3.0.1) (2026-03-04)


### 🐛 Bug Fixes

* update base, fix permissions issue ([#335](https://github.com/open-feature/flagd-testbed/issues/335)) ([fc91669](https://github.com/open-feature/flagd-testbed/commit/fc9166938435eba0401ee2e53a415ced7c5052dd))

## [3.0.0](https://github.com/open-feature/flagd-testbed/compare/v2.15.9...v3.0.0) (2026-03-04)


### ⚠ BREAKING CHANGES

* make default variant optional ([#333](https://github.com/open-feature/flagd-testbed/issues/333))

### ✨ New Features

* make default variant optional ([#333](https://github.com/open-feature/flagd-testbed/issues/333)) ([f0a1dde](https://github.com/open-feature/flagd-testbed/commit/f0a1ddeea3f0dbc5335f91e6fcb728bb3942b9c8))

## [2.15.9](https://github.com/open-feature/flagd-testbed/compare/v2.15.8...v2.15.9) (2026-01-27)


### 🐛 Bug Fixes

* make file update atomic, wait for /start ([#329](https://github.com/open-feature/flagd-testbed/issues/329)) ([64011fa](https://github.com/open-feature/flagd-testbed/commit/64011fad9c8f8b1ce2e06d1c75f3fb952e2b9e66))

## [2.15.8](https://github.com/open-feature/flagd-testbed/compare/v2.15.7...v2.15.8) (2026-01-23)


### 🐛 Bug Fixes

* race condition in /stop ([#327](https://github.com/open-feature/flagd-testbed/issues/327)) ([8bafdaf](https://github.com/open-feature/flagd-testbed/commit/8bafdafde36a17e54de3b682efbefeae6a6d33b0))

## [2.15.7](https://github.com/open-feature/flagd-testbed/compare/v2.15.6...v2.15.7) (2026-01-14)


### 🐛 Bug Fixes

* correct default retryBackoffMaxMs value ([7408867](https://github.com/open-feature/flagd-testbed/commit/740886703c4e58ca9df8b06eca0d347530f116b7))

## [2.15.6](https://github.com/open-feature/flagd-testbed/compare/v2.15.5...v2.15.6) (2026-01-06)


### 🐛 Bug Fixes

* more possible change deadlocks ([#324](https://github.com/open-feature/flagd-testbed/issues/324)) ([e103d93](https://github.com/open-feature/flagd-testbed/commit/e103d932159d7457feb2eaf18e9c51607edf456b))

## [2.15.5](https://github.com/open-feature/flagd-testbed/compare/v2.15.4...v2.15.5) (2026-01-06)


### 🐛 Bug Fixes

* revert ends_with non-string change ([14eb032](https://github.com/open-feature/flagd-testbed/commit/14eb0326cbe390a9db9c2ce5be7f68fc5ff27d9e))

## [2.15.4](https://github.com/open-feature/flagd-testbed/compare/v2.15.3...v2.15.4) (2026-01-06)


### 🐛 Bug Fixes

* deadlock if /change is called during /restart ([#321](https://github.com/open-feature/flagd-testbed/issues/321)) ([4583da2](https://github.com/open-feature/flagd-testbed/commit/4583da2d79eb38b40eab1f136a930c70d2beae58))

## [2.15.3](https://github.com/open-feature/flagd-testbed/compare/v2.15.2...v2.15.3) (2025-11-28)


### 🐛 Bug Fixes

* Refactor in-process sync port scenarios ([#318](https://github.com/open-feature/flagd-testbed/issues/318)) ([1f6845c](https://github.com/open-feature/flagd-testbed/commit/1f6845c3a9f7c9f7a72abbbf2f0303e5af885f9d))

## [2.15.2](https://github.com/open-feature/flagd-testbed/compare/v2.15.1...v2.15.2) (2025-11-27)


### 🐛 Bug Fixes

* Add fatalStatusCodes tags in config gherkin ([#316](https://github.com/open-feature/flagd-testbed/issues/316)) ([49764f6](https://github.com/open-feature/flagd-testbed/commit/49764f6b27198c7447b460034a89dbfe4da50c7d))

## [2.15.1](https://github.com/open-feature/flagd-testbed/compare/v2.15.0...v2.15.1) (2025-11-27)


### 🐛 Bug Fixes

* Add [@sync-port](https://github.com/sync-port) tag to in-process scenarios ([#314](https://github.com/open-feature/flagd-testbed/issues/314)) ([3af557a](https://github.com/open-feature/flagd-testbed/commit/3af557a61c0fac0ce3568eff601bfb24fba9d668))

## [2.15.0](https://github.com/open-feature/flagd-testbed/compare/v2.14.0...v2.15.0) (2025-11-21)


### 🐛 Bug Fixes

* remove file mode from forbidden flagd connection test ([#312](https://github.com/open-feature/flagd-testbed/issues/312)) ([1759a94](https://github.com/open-feature/flagd-testbed/commit/1759a9491388e6c9714d5c048916120f77c8d892))


### ✨ New Features

* Add FLAGD_BASE_IMAGE build argument to Dockerfile ([#308](https://github.com/open-feature/flagd-testbed/issues/308)) ([779adad](https://github.com/open-feature/flagd-testbed/commit/779adad49f118e7a83910bc07c1f67ca2b9a1fe1))
* Add FLAGD_SYNC_PORT support for in-process providers with backwards compatibility ([#310](https://github.com/open-feature/flagd-testbed/issues/310)) ([513f2a9](https://github.com/open-feature/flagd-testbed/commit/513f2a9bfc2f7515b9a366e7d6085336256e864b))
* add missing steps for config and improve wording ([#311](https://github.com/open-feature/flagd-testbed/issues/311)) ([c1f632b](https://github.com/open-feature/flagd-testbed/commit/c1f632b79baf3814087c6e7a943094dfcaacd8a9))
* Support multi-platform build ([#313](https://github.com/open-feature/flagd-testbed/issues/313)) ([e1ff79c](https://github.com/open-feature/flagd-testbed/commit/e1ff79c0bc700319d01699bd962d89cd4d670594))

## [2.14.0](https://github.com/open-feature/flagd-testbed/compare/v2.13.1...v2.14.0) (2025-10-30)


### ✨ New Features

* improve forbidden with options ([#304](https://github.com/open-feature/flagd-testbed/issues/304)) ([00b7cfb](https://github.com/open-feature/flagd-testbed/commit/00b7cfbe902379a025ffb4d1bc45c1854dbbe0b0))

## [2.13.1](https://github.com/open-feature/flagd-testbed/compare/v2.13.0...v2.13.1) (2025-10-30)


### 🧹 Chore

* add test to ensure fatal state on forbidden error ([#756](https://github.com/open-feature/flagd-testbed/issues/756)) ([#302](https://github.com/open-feature/flagd-testbed/issues/302)) ([446a9f5](https://github.com/open-feature/flagd-testbed/commit/446a9f53ffe0756a75cd003af1826d16c32c073c))

## [2.13.0](https://github.com/open-feature/flagd-testbed/compare/v2.12.0...v2.13.0) (2025-09-09)


### ✨ New Features

* Envoy connection lost test added (needs working targetURI) ([#300](https://github.com/open-feature/flagd-testbed/issues/300)) ([7565c27](https://github.com/open-feature/flagd-testbed/commit/7565c2723a0e79a0d89ac8800d8272621f8e74c7))

## [2.12.0](https://github.com/open-feature/flagd-testbed/compare/v2.11.1...v2.12.0) (2025-09-06)


### 🐛 Bug Fixes

* release please ([#298](https://github.com/open-feature/flagd-testbed/issues/298)) ([074fe66](https://github.com/open-feature/flagd-testbed/commit/074fe66d22df864af3b8abf308939f5656bf8d02))
* release please ([#299](https://github.com/open-feature/flagd-testbed/issues/299)) ([3962ad3](https://github.com/open-feature/flagd-testbed/commit/3962ad302f75afced1a196e3d106172394252cb6))
* replace githubaction with newer version ([#290](https://github.com/open-feature/flagd-testbed/issues/290)) ([95d0fa1](https://github.com/open-feature/flagd-testbed/commit/95d0fa1295fabe14295e586e7a2a5cf0de414031))


### ✨ New Features

* add envoy via docker compose ([#283](https://github.com/open-feature/flagd-testbed/issues/283)) ([27b764b](https://github.com/open-feature/flagd-testbed/commit/27b764ba998d672572f04723405e6c6f6edadfdf))


### 🧹 Chore

* add CODEOWNERS ([89c9af6](https://github.com/open-feature/flagd-testbed/commit/89c9af69a7f5feecddbb6d5bcbabbc295604bb1b))
* add docker compose to release please config ([#284](https://github.com/open-feature/flagd-testbed/issues/284)) ([8580989](https://github.com/open-feature/flagd-testbed/commit/858098946e046400db8861c534de58e3993a85f6))
* **deps:** update google-github-actions/release-please-action action to v4 ([#86](https://github.com/open-feature/flagd-testbed/issues/86)) ([690a2b4](https://github.com/open-feature/flagd-testbed/commit/690a2b4c691153f176badb91127b94236f88099a))
* fix version in docker compose for update ([#285](https://github.com/open-feature/flagd-testbed/issues/285)) ([de20bec](https://github.com/open-feature/flagd-testbed/commit/de20bec8fa4277f2b41cae6e74c2b091a9f57dcf))
* fix version in docker compose for update ([#286](https://github.com/open-feature/flagd-testbed/issues/286)) ([34bfe79](https://github.com/open-feature/flagd-testbed/commit/34bfe792e0a813a8e5abd9e23831c3fe73d75f94))
* fix version in docker compose for update ([#287](https://github.com/open-feature/flagd-testbed/issues/287)) ([4233c92](https://github.com/open-feature/flagd-testbed/commit/4233c92e9758adae13b1f4604f1416404e424a15))

## [2.11.1](https://github.com/open-feature/flagd-testbed/compare/v2.11.0...v2.11.1) (2025-07-29)


### 🧹 Chore

* **deps:** update ghcr.io/open-feature/flagd docker tag to v0.12.9 ([#279](https://github.com/open-feature/flagd-testbed/issues/279)) ([566e201](https://github.com/open-feature/flagd-testbed/commit/566e201274ba2121310f3f5ec59e2b3fd0c49f4b))

## [2.11.0](https://github.com/open-feature/flagd-testbed/compare/v2.10.2...v2.11.0) (2025-07-28)


### ✨ New Features

* Add tests for temporary metadata toggle ([#277](https://github.com/open-feature/flagd-testbed/issues/277)) ([72fd80b](https://github.com/open-feature/flagd-testbed/commit/72fd80b00e904302da0bb23bb6baeb754c968abf))
* **config:** migrate renovate config ([#275](https://github.com/open-feature/flagd-testbed/issues/275)) ([98e7568](https://github.com/open-feature/flagd-testbed/commit/98e75685aedd09239817872d1e16e37241fdb0de))

## [2.10.2](https://github.com/open-feature/flagd-testbed/compare/v2.10.1...v2.10.2) (2025-07-15)


### 🧹 Chore

* **deps:** update ghcr.io/open-feature/flagd docker tag to v0.12.7 ([#274](https://github.com/open-feature/flagd-testbed/issues/274)) ([c1846c2](https://github.com/open-feature/flagd-testbed/commit/c1846c2756f5eb73c0c670023cbc09a10079027f))

## [2.10.1](https://github.com/open-feature/flagd-testbed/compare/v2.10.0...v2.10.1) (2025-07-15)


### 🧹 Chore

* **deps:** update ghcr.io/open-feature/flagd docker tag to v0.12.6 ([#272](https://github.com/open-feature/flagd-testbed/issues/272)) ([0854719](https://github.com/open-feature/flagd-testbed/commit/08547190e1090cdd4c6506903df9dc87b2d474cc))

## [2.10.0](https://github.com/open-feature/flagd-testbed/compare/v2.9.0...v2.10.0) (2025-07-14)


### ✨ New Features

* add tests for no defaultVariant ([#269](https://github.com/open-feature/flagd-testbed/issues/269)) ([d31f2f9](https://github.com/open-feature/flagd-testbed/commit/d31f2f9179d8224ca606f233b6d3d918cf94c909))

## [2.9.0](https://github.com/open-feature/flagd-testbed/compare/v2.8.0...v2.9.0) (2025-07-14)


### ✨ New Features

* extend edge case tests with error codes ([758fbd5](https://github.com/open-feature/flagd-testbed/commit/758fbd5b84731c1a96dbd186484c46d3b8f746ed))


### 🧹 Chore

* **deps:** update docker/build-push-action digest to 14487ce ([#260](https://github.com/open-feature/flagd-testbed/issues/260)) ([488342b](https://github.com/open-feature/flagd-testbed/commit/488342b7ee3fec57d686407b47acad21d09681e8))
* **deps:** update docker/build-push-action digest to 1dc7386 ([#263](https://github.com/open-feature/flagd-testbed/issues/263)) ([cb8e66a](https://github.com/open-feature/flagd-testbed/commit/cb8e66ae33a75a271e54fd73664701913f5dffd8))
* **deps:** update docker/build-push-action digest to 2634353 ([#264](https://github.com/open-feature/flagd-testbed/issues/264)) ([0a2759b](https://github.com/open-feature/flagd-testbed/commit/0a2759b32723214ba834ec4d52b4f58af5fb99a0))
* **deps:** update ghcr.io/open-feature/flagd docker tag to v0.12.4 ([#265](https://github.com/open-feature/flagd-testbed/issues/265)) ([aa74d0e](https://github.com/open-feature/flagd-testbed/commit/aa74d0e5b329075377582c6fa22ccf43a94eb573))
* **deps:** update ghcr.io/open-feature/flagd docker tag to v0.12.5 ([#267](https://github.com/open-feature/flagd-testbed/issues/267)) ([cc576c1](https://github.com/open-feature/flagd-testbed/commit/cc576c1764eea0828cc8667fb7bde803df94aef7))
* Update readme to represent the most recent status ([#262](https://github.com/open-feature/flagd-testbed/issues/262)) ([6567462](https://github.com/open-feature/flagd-testbed/commit/65674628b55bdd4bf96330b01b4c82ab3ce221de))

## [2.8.0](https://github.com/open-feature/flagd-testbed/compare/v2.7.4...v2.8.0) (2025-04-22)


### 🐛 Bug Fixes

* **deps:** update module github.com/fsnotify/fsnotify to v1.9.0 ([#255](https://github.com/open-feature/flagd-testbed/issues/255)) ([6c4f2a2](https://github.com/open-feature/flagd-testbed/commit/6c4f2a2a3d411fc8bc8ccfb430e13c5fdb928f63))


### ✨ New Features

* add verification for provider id ([#254](https://github.com/open-feature/flagd-testbed/issues/254)) ([f7aef36](https://github.com/open-feature/flagd-testbed/commit/f7aef36f9a0d2ae1927a932efcfa32f321db802c))

## [2.7.4](https://github.com/open-feature/flagd-testbed/compare/v2.7.3...v2.7.4) (2025-04-22)


### 🐛 Bug Fixes

* change object return value to double ([#257](https://github.com/open-feature/flagd-testbed/issues/257)) ([d93c34f](https://github.com/open-feature/flagd-testbed/commit/d93c34f838f0cf36c840d271aada11ef89d61e86))


### 🧹 Chore

* **deps:** update actions/setup-node digest to 49933ea ([#256](https://github.com/open-feature/flagd-testbed/issues/256)) ([d9cfcb6](https://github.com/open-feature/flagd-testbed/commit/d9cfcb62bf6ed001405ff8b081bebf0c5a6f348a))
* **deps:** update ghcr.io/open-feature/flagd docker tag to v0.12.3 ([#252](https://github.com/open-feature/flagd-testbed/issues/252)) ([344df39](https://github.com/open-feature/flagd-testbed/commit/344df397034d9a9e0169685870ec6be993f48e6c))

## [2.7.3](https://github.com/open-feature/flagd-testbed/compare/v2.7.2...v2.7.3) (2025-03-25)


### 🐛 Bug Fixes

* handle buffer scan more graciously and print to terminal ([#250](https://github.com/open-feature/flagd-testbed/issues/250)) ([6936601](https://github.com/open-feature/flagd-testbed/commit/69366010d377bedfdedcaf2b6eacf9b7740f4e31))

## [2.7.2](https://github.com/open-feature/flagd-testbed/compare/v2.7.1...v2.7.2) (2025-03-21)


### 🐛 Bug Fixes

* Remove combined flags file on restart ([#248](https://github.com/open-feature/flagd-testbed/issues/248)) ([47c2e37](https://github.com/open-feature/flagd-testbed/commit/47c2e37e41c9c742cf4062a259a88d26d368aebb))

## [2.7.1](https://github.com/open-feature/flagd-testbed/compare/v2.7.0...v2.7.1) (2025-03-21)


### 🐛 Bug Fixes

* reintroduce change flag request and increase test stability ([#246](https://github.com/open-feature/flagd-testbed/issues/246)) ([c51ffe5](https://github.com/open-feature/flagd-testbed/commit/c51ffe5b45466e46620e7623ef6cbd85edbbc393))

## [2.7.0](https://github.com/open-feature/flagd-testbed/compare/v2.6.1...v2.7.0) (2025-03-19)


### ✨ New Features

* add a config for flag set metadata to circumvent flagd bug with metadata merging ([#244](https://github.com/open-feature/flagd-testbed/issues/244)) ([9d00dc0](https://github.com/open-feature/flagd-testbed/commit/9d00dc029c0e1375a87ff1000e22d7923f4aab70))

## [2.6.1](https://github.com/open-feature/flagd-testbed/compare/v2.6.0...v2.6.1) (2025-03-18)


### 🐛 Bug Fixes

* make flag keys unique as a workaround for selector issue ([#242](https://github.com/open-feature/flagd-testbed/issues/242)) ([099895a](https://github.com/open-feature/flagd-testbed/commit/099895a7b95fef427fa21fde4192d9082980cd40))

## [2.6.0](https://github.com/open-feature/flagd-testbed/compare/v2.5.0...v2.6.0) (2025-03-18)


### ✨ New Features

* Add testcases for targeted zero values ([#239](https://github.com/open-feature/flagd-testbed/issues/239)) ([60a0efc](https://github.com/open-feature/flagd-testbed/commit/60a0efc4da0f583670855f7f686e5e2162eb0902))
* Flagd metadata ([#241](https://github.com/open-feature/flagd-testbed/issues/241)) ([43f2131](https://github.com/open-feature/flagd-testbed/commit/43f21319eb7f8836ee849baace37f43c4824418e))
* listening for logs before returning a http status code ([#230](https://github.com/open-feature/flagd-testbed/issues/230)) ([fe1843d](https://github.com/open-feature/flagd-testbed/commit/fe1843d1b23431eaf481b84ac18e6076904bc4c0))


### 🧹 Chore

* **deps:** update actions/setup-node digest to cdca736 ([#240](https://github.com/open-feature/flagd-testbed/issues/240)) ([6bfd5af](https://github.com/open-feature/flagd-testbed/commit/6bfd5afd173813ec9b841d94e31110da4706e5e2))
* **deps:** update docker/build-push-action digest to 471d1dc ([#236](https://github.com/open-feature/flagd-testbed/issues/236)) ([09287e8](https://github.com/open-feature/flagd-testbed/commit/09287e8bbc8e61adbf0d3470d6e3bcc73e2c8be5))
* **deps:** update docker/login-action digest to 74a5d14 ([#238](https://github.com/open-feature/flagd-testbed/issues/238)) ([0bada4f](https://github.com/open-feature/flagd-testbed/commit/0bada4f3139ae9d5ad347b3642f893d65e6c0a04))
* **deps:** update ghcr.io/open-feature/flagd docker tag to v0.12.2 ([#234](https://github.com/open-feature/flagd-testbed/issues/234)) ([22fb939](https://github.com/open-feature/flagd-testbed/commit/22fb939025828a76cb89d8c945247794a43208bf))

## [2.5.0](https://github.com/open-feature/flagd-testbed/compare/v2.4.0...v2.5.0) (2025-02-20)


### ✨ New Features

* improve contextEnrichment to handle special cases. ([#229](https://github.com/open-feature/flagd-testbed/issues/229)) ([fe7aecb](https://github.com/open-feature/flagd-testbed/commit/fe7aecb6779e9df10f51c3c6e5f3fbc55e93264e))


### 🧹 Chore

* **deps:** update docker/build-push-action digest to 0adf995 ([#232](https://github.com/open-feature/flagd-testbed/issues/232)) ([1ddd993](https://github.com/open-feature/flagd-testbed/commit/1ddd99309573e852dc3069fb6d2cf69ba02306fa))

## [2.4.0](https://github.com/open-feature/flagd-testbed/compare/v2.3.1...v2.4.0) (2025-02-18)


### ✨ New Features

* add context-sensitive test with connection err ([#227](https://github.com/open-feature/flagd-testbed/issues/227)) ([0e27325](https://github.com/open-feature/flagd-testbed/commit/0e2732504877b15b28e5cc50acd90e1ccf289d98))


### 🧹 Chore

* add [@grace](https://github.com/grace) to contextEnrichment test ([8901a79](https://github.com/open-feature/flagd-testbed/commit/8901a7916822a0e7f670407fc66cbb15af4bac18))

## [2.3.1](https://github.com/open-feature/flagd-testbed/compare/v2.3.0...v2.3.1) (2025-02-18)


### 🐛 Bug Fixes

* Casesensitive messages for context hydration. ([#225](https://github.com/open-feature/flagd-testbed/issues/225)) ([c610b60](https://github.com/open-feature/flagd-testbed/commit/c610b6018533071921a7a5f4e3d5d432b446f481))

## [2.3.0](https://github.com/open-feature/flagd-testbed/compare/v2.2.0...v2.3.0) (2025-02-18)


### ✨ New Features

* Context value hydration via flagd ([#223](https://github.com/open-feature/flagd-testbed/issues/223)) ([b028f20](https://github.com/open-feature/flagd-testbed/commit/b028f20d5fad40fef7902d779c29f0c5e090f208))

## [2.2.0](https://github.com/open-feature/flagd-testbed/compare/v2.1.0...v2.2.0) (2025-02-13)


### ✨ New Features

* add selector tests ([#221](https://github.com/open-feature/flagd-testbed/issues/221)) ([813011d](https://github.com/open-feature/flagd-testbed/commit/813011dd4f45af5dc1ad32384e6c37cdf38e1fe8))


### 🧹 Chore

* **deps:** update golang docker tag to v1.24 ([#219](https://github.com/open-feature/flagd-testbed/issues/219)) ([cbb1563](https://github.com/open-feature/flagd-testbed/commit/cbb1563eddf87b6ec23e3219c34576f3f54b0b6d))

## [2.1.0](https://github.com/open-feature/flagd-testbed/compare/v2.0.1...v2.1.0) (2025-02-06)


### ✨ New Features

* remove redundant checks in events ([#217](https://github.com/open-feature/flagd-testbed/issues/217)) ([b8a2ff9](https://github.com/open-feature/flagd-testbed/commit/b8a2ff9ce4710a21c58d08f0cfd0bd9296b25fcc))

## [2.0.1](https://github.com/open-feature/flagd-testbed/compare/v2.0.0...v2.0.1) (2025-02-06)


### 🐛 Bug Fixes

* race condition in events ([#216](https://github.com/open-feature/flagd-testbed/issues/216)) ([2c820e4](https://github.com/open-feature/flagd-testbed/commit/2c820e4b3424b0538ac474e9ba743e05d1499e38))


### 🧹 Chore

* **deps:** update ghcr.io/open-feature/flagd docker tag to v0.12.1 ([#214](https://github.com/open-feature/flagd-testbed/issues/214)) ([ecd7e9e](https://github.com/open-feature/flagd-testbed/commit/ecd7e9e07f207d42e08a58a96895b634b499ad3d))

## [2.0.0](https://github.com/open-feature/flagd-testbed/compare/v1.4.0...v2.0.0) (2025-02-04)


### ⚠ BREAKING CHANGES

* offline file an own resolver ([#195](https://github.com/open-feature/flagd-testbed/issues/195))

### ✨ New Features

* offline file an own resolver ([#195](https://github.com/open-feature/flagd-testbed/issues/195)) ([ef03ed0](https://github.com/open-feature/flagd-testbed/commit/ef03ed05c3f30183e796ae78a617325313b1e8dd))


### 🧹 Chore

* **deps:** update ghcr.io/open-feature/flagd docker tag to v0.12.0 ([#212](https://github.com/open-feature/flagd-testbed/issues/212)) ([6c095cf](https://github.com/open-feature/flagd-testbed/commit/6c095cfdd13206e8a9cafb83ef866ed39cb6dcbf))

## [1.4.0](https://github.com/open-feature/flagd-testbed/compare/v1.3.3...v1.4.0) (2025-01-28)


### ✨ New Features

* utilize docker image functionality also for file provider ([#211](https://github.com/open-feature/flagd-testbed/issues/211)) ([93ec8ef](https://github.com/open-feature/flagd-testbed/commit/93ec8efadfc18bd7acbbcd4fe2a80be21cbb1b04))


### 🧹 Chore

* **deps:** update actions/setup-node digest to 1d0ff46 ([#210](https://github.com/open-feature/flagd-testbed/issues/210)) ([0af879c](https://github.com/open-feature/flagd-testbed/commit/0af879c5d3a6bc010f4714fbe4afcf6e94c13738))
* **deps:** update docker/build-push-action digest to ca877d9 ([#209](https://github.com/open-feature/flagd-testbed/issues/209)) ([75e8b97](https://github.com/open-feature/flagd-testbed/commit/75e8b97d1ec5c726933c61f45b8076283b155df6))
* **deps:** update ghcr.io/open-feature/flagd docker tag to v0.11.8 ([#207](https://github.com/open-feature/flagd-testbed/issues/207)) ([9f3e13e](https://github.com/open-feature/flagd-testbed/commit/9f3e13e16fa6dd6d50bf6a79d86cf3e8bbc3cd18))

## [1.3.3](https://github.com/open-feature/flagd-testbed/compare/v1.3.2...v1.3.3) (2025-01-21)


### 🐛 Bug Fixes

* **launchpad:** improve gherkin file for new launchpad ([#205](https://github.com/open-feature/flagd-testbed/issues/205)) ([73ec93a](https://github.com/open-feature/flagd-testbed/commit/73ec93a287829b61e649d9c0385b6d7b420e6962))

## [1.3.2](https://github.com/open-feature/flagd-testbed/compare/v1.3.1...v1.3.2) (2025-01-20)


### 🐛 Bug Fixes

* **launchpad:** improve gherkin file for new launchpad ([#203](https://github.com/open-feature/flagd-testbed/issues/203)) ([3669769](https://github.com/open-feature/flagd-testbed/commit/3669769899ccc7a7e24e1cb897e24da7b3fd75a8))


### 🧹 Chore

* use release bot ([#202](https://github.com/open-feature/flagd-testbed/issues/202)) ([dd046cd](https://github.com/open-feature/flagd-testbed/commit/dd046cdba0f131bb77a7f56dc13bfe89e46c90f7))

## [1.3.1](https://github.com/open-feature/flagd-testbed/compare/v1.3.0...v1.3.1) (2025-01-20)


### 🐛 Bug Fixes

* **launchpad:** add missing flag file ([8e4e125](https://github.com/open-feature/flagd-testbed/commit/8e4e125e063751f67683c9c8fbddf7e48d4eb368))
* **launchpad:** add missing flag file ([4ed91a6](https://github.com/open-feature/flagd-testbed/commit/4ed91a6bdc644e3f4dfec3c701f3b7ec12947de6))

## [1.3.0](https://github.com/open-feature/flagd-testbed/compare/v1.2.0...v1.3.0) (2025-01-20)


### ✨ New Features

* **launchpad:** adding restart to launchpad ([#199](https://github.com/open-feature/flagd-testbed/issues/199)) ([87bd6d3](https://github.com/open-feature/flagd-testbed/commit/87bd6d3ef581a5351676f718827b685c640ffdb0))

## [1.2.0](https://github.com/open-feature/flagd-testbed/compare/v1.1.1...v1.2.0) (2025-01-20)


### ✨ New Features

* **launchpad:** adding a launchpad to control flagd ([#194](https://github.com/open-feature/flagd-testbed/issues/194)) ([dbad001](https://github.com/open-feature/flagd-testbed/commit/dbad00186b293260ae034322424c60de641c96e6))


### 🧹 Chore

* **deps:** update golang docker tag to v1.23 ([#197](https://github.com/open-feature/flagd-testbed/issues/197)) ([70bc13d](https://github.com/open-feature/flagd-testbed/commit/70bc13df8548a79ae8b0ffd0ca3350ca849e3d2f))

## [1.1.1](https://github.com/open-feature/flagd-testbed/compare/v1.1.0...v1.1.1) (2025-01-16)


### 🧹 Chore

* **deps:** update ghcr.io/open-feature/flagd docker tag to v0.11.7 ([#192](https://github.com/open-feature/flagd-testbed/issues/192)) ([7581f27](https://github.com/open-feature/flagd-testbed/commit/7581f2719938da8e11406e8761b91e59ab3f6674))
* **deps:** update marocchino/sticky-pull-request-comment digest to 52423e0 ([#193](https://github.com/open-feature/flagd-testbed/issues/193)) ([73d4391](https://github.com/open-feature/flagd-testbed/commit/73d4391ba40d9f1842e1a83f2e5cf074f66d5449))
* remove comment in flagd-testbed dockerfile ([#191](https://github.com/open-feature/flagd-testbed/issues/191)) ([5aa03a0](https://github.com/open-feature/flagd-testbed/commit/5aa03a0e45ffb76f6376e29cc5bbdf5b6c4cdca6))
* update release-please-config.json ([9ca8f26](https://github.com/open-feature/flagd-testbed/commit/9ca8f26d7cd1381aa175b9e8c0833d0a4f956c55))

## [1.1.0](https://github.com/open-feature/flagd-testbed/compare/v1.0.0...v1.1.0) (2025-01-15)


### Features

* **gherkin:** improve gherkin files ([#184](https://github.com/open-feature/flagd-testbed/issues/184)) ([10bee10](https://github.com/open-feature/flagd-testbed/commit/10bee10e44e4ee34dfd54d44535783e5a5f20000))

## [1.0.0](https://github.com/open-feature/flagd-testbed/compare/v0.5.21...v1.0.0) (2025-01-08)


### ⚠ BREAKING CHANGES

* rework gherkin files and structure ([#161](https://github.com/open-feature/flagd-testbed/issues/161))

### Features

* rework gherkin files and structure ([#161](https://github.com/open-feature/flagd-testbed/issues/161)) ([f20cda1](https://github.com/open-feature/flagd-testbed/commit/f20cda130a5c5f498021157ae4e727f7404c604b))


### Bug Fixes

* release please config ([#180](https://github.com/open-feature/flagd-testbed/issues/180)) ([012d613](https://github.com/open-feature/flagd-testbed/commit/012d613052121de040dafa7871b46e5b60a170fe))
* release please config ([#181](https://github.com/open-feature/flagd-testbed/issues/181)) ([e6787e8](https://github.com/open-feature/flagd-testbed/commit/e6787e8f73ab1594b026918d4c2c72dd803eff27))

## [0.5.21](https://github.com/open-feature/flagd-testbed/compare/v0.5.20...v0.5.21) (2025-01-03)


### Features

* unix socket image ([#176](https://github.com/open-feature/flagd-testbed/issues/176)) ([a31c7d9](https://github.com/open-feature/flagd-testbed/commit/a31c7d900fa22d3a5abd863d9758565946775d95))

## [0.5.20](https://github.com/open-feature/flagd-testbed/compare/v0.5.19...v0.5.20) (2024-12-25)


### Features

* move to grace period from grace attempts ([#172](https://github.com/open-feature/flagd-testbed/issues/172)) ([56a600f](https://github.com/open-feature/flagd-testbed/commit/56a600fd0f9bcdcc435ac41ed02edcf832a01b3c))

## [0.5.19](https://github.com/open-feature/flagd-testbed/compare/v0.5.18...v0.5.19) (2024-12-17)


### Features

* add certificates for ssl test and an ssl test image ([#168](https://github.com/open-feature/flagd-testbed/issues/168)) ([8177dc0](https://github.com/open-feature/flagd-testbed/commit/8177dc0c4bde7ddadb5a939f55ee70663ca485b9))

## [0.5.18](https://github.com/open-feature/flagd-testbed/compare/v0.5.17...v0.5.18) (2024-12-16)


### Features

* add yaml file with current version, to easier fetch images corr… ([#169](https://github.com/open-feature/flagd-testbed/issues/169)) ([ac1263a](https://github.com/open-feature/flagd-testbed/commit/ac1263af53f3d9380bfe4732034f4282f9a93228))

## [0.5.17](https://github.com/open-feature/flagd-testbed/compare/v0.5.16...v0.5.17) (2024-12-06)


### Features

* add dedicated gherkin file for events (and grace attempts) ([#164](https://github.com/open-feature/flagd-testbed/issues/164)) ([22ab80c](https://github.com/open-feature/flagd-testbed/commit/22ab80cf429f3685765ed445110e8a530d973bb1))

## [0.5.16](https://github.com/open-feature/flagd-testbed/compare/v0.5.15...v0.5.16) (2024-12-06)


### Features

* rework config gherkin file ([#162](https://github.com/open-feature/flagd-testbed/issues/162)) ([b987798](https://github.com/open-feature/flagd-testbed/commit/b98779834a2c13ff2d573d2ee7166adfe1020395))

## [0.5.15](https://github.com/open-feature/flagd-testbed/compare/v0.5.14...v0.5.15) (2024-12-02)


### Bug Fixes

* remove comment for release please ([#157](https://github.com/open-feature/flagd-testbed/issues/157)) ([3d4866d](https://github.com/open-feature/flagd-testbed/commit/3d4866dece21a99b833139a82d694f70149dddd9))

## [0.5.14](https://github.com/open-feature/flagd-testbed/compare/v0.5.13...v0.5.14) (2024-12-02)


### Features

* add Gherking file for config ([#156](https://github.com/open-feature/flagd-testbed/issues/156)) ([fe9c3c8](https://github.com/open-feature/flagd-testbed/commit/fe9c3c88d1b684c9536df1d652de5a43df185510))
* Gherkin file for caching evaluation ([#155](https://github.com/open-feature/flagd-testbed/issues/155)) ([a04a65e](https://github.com/open-feature/flagd-testbed/commit/a04a65eb625fa68309fe4f5a049169f5192e5995))
* remove sync server ([#114](https://github.com/open-feature/flagd-testbed/issues/114)) ([#153](https://github.com/open-feature/flagd-testbed/issues/153)) ([496f116](https://github.com/open-feature/flagd-testbed/commit/496f11687313ed7cd77351b47003a3811293f771))

## [0.5.13](https://github.com/open-feature/flagd-testbed/compare/v0.5.12...v0.5.13) (2024-10-11)


### Bug Fixes

* up 20, down 5 ([ee12b9c](https://github.com/open-feature/flagd-testbed/commit/ee12b9ca4600f125139a5a874e8d07cb6d6b9d82))

## [0.5.12](https://github.com/open-feature/flagd-testbed/compare/v0.5.11...v0.5.12) (2024-10-11)


### Bug Fixes

* restart once ([6249dde](https://github.com/open-feature/flagd-testbed/commit/6249dde65787ae1fac7ea7d4808ea91c073080bc))

## [0.5.11](https://github.com/open-feature/flagd-testbed/compare/v0.5.10...v0.5.11) (2024-10-10)


### Bug Fixes

* back to 10s ([1ae8d2e](https://github.com/open-feature/flagd-testbed/commit/1ae8d2e24cc4a7cf5afc0014e8a39425cc5731d7))

## [0.5.10](https://github.com/open-feature/flagd-testbed/compare/v0.5.9...v0.5.10) (2024-10-10)


### Bug Fixes

* force republish ([a53b317](https://github.com/open-feature/flagd-testbed/commit/a53b317e37fa722d146322a1c442f8fc857d0529))

## [0.5.9](https://github.com/open-feature/flagd-testbed/compare/v0.5.8...v0.5.9) (2024-10-10)


### Bug Fixes

* back to 5s ([c1371f5](https://github.com/open-feature/flagd-testbed/commit/c1371f52f088ef351915590eb6daefa99083db64))

## [0.5.8](https://github.com/open-feature/flagd-testbed/compare/v0.5.7...v0.5.8) (2024-10-10)


### Bug Fixes

* up for 10s ([066d03b](https://github.com/open-feature/flagd-testbed/commit/066d03b2211e8288c7e920cc695f7d69e8c5db9d))

## [0.5.7](https://github.com/open-feature/flagd-testbed/compare/v0.5.6...v0.5.7) (2024-10-10)


### Bug Fixes

* on/off 5s ([#142](https://github.com/open-feature/flagd-testbed/issues/142)) ([9246bf6](https://github.com/open-feature/flagd-testbed/commit/9246bf6c0cd158332a846074dd9bc83aa2dc78c6))

## [0.5.6](https://github.com/open-feature/flagd-testbed/compare/v0.5.5...v0.5.6) (2024-07-04)


### Bug Fixes

* correct assertions for shorthand targeting ([#135](https://github.com/open-feature/flagd-testbed/issues/135)) ([5b685c2](https://github.com/open-feature/flagd-testbed/commit/5b685c2d1f2dc36e83923fb00e492e64b278ee41))

## [0.5.5](https://github.com/open-feature/flagd-testbed/compare/v0.5.4...v0.5.5) (2024-06-28)


### Features

* fractional non-percentage and shorthand ([#132](https://github.com/open-feature/flagd-testbed/issues/132)) ([c673bf0](https://github.com/open-feature/flagd-testbed/commit/c673bf0fb6efca9d9675dd751ddd4459f87d86b4))


### Bug Fixes

* **deps:** update golang.org/x/exp digest to 4c93da0 ([#125](https://github.com/open-feature/flagd-testbed/issues/125)) ([7d9c634](https://github.com/open-feature/flagd-testbed/commit/7d9c634e009365458bda370b51dc0aa6e9b81e5d))
* **deps:** update golang.org/x/exp digest to 7f521ea ([#127](https://github.com/open-feature/flagd-testbed/issues/127)) ([5025939](https://github.com/open-feature/flagd-testbed/commit/50259398a86e8547358025d92196c4785d51a543))
* **deps:** update module buf.build/gen/go/open-feature/flagd/grpc/go to v1.3.0-20240215170432-1e611e2999cc.3 ([#121](https://github.com/open-feature/flagd-testbed/issues/121)) ([c9e0be3](https://github.com/open-feature/flagd-testbed/commit/c9e0be36e89ad33aa99b8e32b40d67e9bf350f88))
* **deps:** update module buf.build/gen/go/open-feature/flagd/grpc/go to v1.4.0-20240215170432-1e611e2999cc.1 ([#128](https://github.com/open-feature/flagd-testbed/issues/128)) ([b69dea2](https://github.com/open-feature/flagd-testbed/commit/b69dea2277c528ac964e7287e69a43b2cbc8cdc4))
* **deps:** update module buf.build/gen/go/open-feature/flagd/protocolbuffers/go to v1.34.1-20240215170432-1e611e2999cc.1 ([#122](https://github.com/open-feature/flagd-testbed/issues/122)) ([b16fb9b](https://github.com/open-feature/flagd-testbed/commit/b16fb9ba6c962f56db6e47f0d8387030e4dcfea0))
* **deps:** update module buf.build/gen/go/open-feature/flagd/protocolbuffers/go to v1.34.2-20240215170432-1e611e2999cc.2 ([#130](https://github.com/open-feature/flagd-testbed/issues/130)) ([690a9dd](https://github.com/open-feature/flagd-testbed/commit/690a9ddc2f57156e0abccf3edf9aca40d9573fe9))
* **deps:** update module google.golang.org/grpc to v1.64.0 ([#124](https://github.com/open-feature/flagd-testbed/issues/124)) ([91cb477](https://github.com/open-feature/flagd-testbed/commit/91cb47786290ffc611e7970211a7ff63799b85c8))

## [0.5.4](https://github.com/open-feature/flagd-testbed/compare/v0.5.3...v0.5.4) (2024-04-10)


### Features

* bump flagd to new release ([#118](https://github.com/open-feature/flagd-testbed/issues/118)) ([def1f0b](https://github.com/open-feature/flagd-testbed/commit/def1f0b2f486c8dbb23aa98ccc3b2672bf42cb0a))

## [0.5.3](https://github.com/open-feature/flagd-testbed/compare/v0.5.2...v0.5.3) (2024-04-08)


### Features

* test multiple fractional flags with shared seed ([#115](https://github.com/open-feature/flagd-testbed/issues/115)) ([25544e4](https://github.com/open-feature/flagd-testbed/commit/25544e43d65500ea085d6f0e242b9a616a51f776))


### Bug Fixes

* **deps:** update golang.org/x/exp digest to a685a6e ([#113](https://github.com/open-feature/flagd-testbed/issues/113)) ([620df72](https://github.com/open-feature/flagd-testbed/commit/620df72fe2982004ffe9c3e9798de95e92178084))

## [0.5.2](https://github.com/open-feature/flagd-testbed/compare/v0.5.1...v0.5.2) (2024-02-22)


### Bug Fixes

* **deps:** update golang.org/x/exp digest to ec58324 ([#100](https://github.com/open-feature/flagd-testbed/issues/100)) ([210c78b](https://github.com/open-feature/flagd-testbed/commit/210c78b292e2ff4ad805ea953f956c31a5c5751a))
* **deps:** update module google.golang.org/grpc to v1.61.1 ([#106](https://github.com/open-feature/flagd-testbed/issues/106)) ([8201fdc](https://github.com/open-feature/flagd-testbed/commit/8201fdc5afe261174c9abf141b1ad4efa9492c94))
* update server.go to use new metadata struct ([#112](https://github.com/open-feature/flagd-testbed/issues/112)) ([6780f99](https://github.com/open-feature/flagd-testbed/commit/6780f9960832be94674b4b62edd85057640b4fbe))

## [0.5.1](https://github.com/open-feature/flagd-testbed/compare/v0.5.0...v0.5.1) (2024-02-13)


### Features

* provider unavailable, targeting key tests ([#103](https://github.com/open-feature/flagd-testbed/issues/103)) ([db43977](https://github.com/open-feature/flagd-testbed/commit/db439774595a8f430cda82c452eaf31ff9fb836b))

## [0.5.0](https://github.com/open-feature/flagd-testbed/compare/v0.4.11...v0.5.0) (2024-02-06)


### ⚠ BREAKING CHANGES

* add new sync proto, rm old sync proto ([#99](https://github.com/open-feature/flagd-testbed/issues/99))

### Features

* add new sync proto, rm old sync proto ([#99](https://github.com/open-feature/flagd-testbed/issues/99)) ([fed2389](https://github.com/open-feature/flagd-testbed/commit/fed23894bebae378f5fc7c01f1b86ef8dbf1b05e))

## [0.4.11](https://github.com/open-feature/flagd-testbed/compare/v0.4.10...v0.4.11) (2024-01-26)


### Features

* Improve sync service  ([#97](https://github.com/open-feature/flagd-testbed/issues/97)) ([99bd668](https://github.com/open-feature/flagd-testbed/commit/99bd668c58403d2676218ca669b38bf7f98f46fb))

## [0.4.10](https://github.com/open-feature/flagd-testbed/compare/v0.4.9...v0.4.10) (2023-12-22)


### Bug Fixes

* **deps:** update golang.org/x/exp digest to dc181d7 ([#56](https://github.com/open-feature/flagd-testbed/issues/56)) ([bd04499](https://github.com/open-feature/flagd-testbed/commit/bd044994e61eef54b91dd0e6d6b67107aa2b233e))
* **deps:** update module github.com/fsnotify/fsnotify to v1.7.0 ([#75](https://github.com/open-feature/flagd-testbed/issues/75)) ([d59613e](https://github.com/open-feature/flagd-testbed/commit/d59613e19543a991a6b504463be06d85036a575b))
* **deps:** update module google.golang.org/grpc to v1.60.1 ([#57](https://github.com/open-feature/flagd-testbed/issues/57)) ([aef5f27](https://github.com/open-feature/flagd-testbed/commit/aef5f273bc759a5c4c087dda0490a52bbc4ddb4b))

## [0.4.9](https://github.com/open-feature/flagd-testbed/compare/v0.4.8...v0.4.9) (2023-12-15)


### Features

* add empty context test ([#88](https://github.com/open-feature/flagd-testbed/issues/88)) ([ca1d46c](https://github.com/open-feature/flagd-testbed/commit/ca1d46c9f569408d670a5ce4d349a13df5656b46))

## [0.4.8](https://github.com/open-feature/flagd-testbed/compare/v0.4.7...v0.4.8) (2023-12-05)


### Features

* add tests for config edge cases ([#85](https://github.com/open-feature/flagd-testbed/issues/85)) ([14eadc1](https://github.com/open-feature/flagd-testbed/commit/14eadc106a1ecdc2f381a5eee83b4f111cca3f3c))

## [0.4.7](https://github.com/open-feature/flagd-testbed/compare/v0.4.6...v0.4.7) (2023-11-27)


### Bug Fixes

* update flagd ([e65517f](https://github.com/open-feature/flagd-testbed/commit/e65517f247bb7d60f8036f6019c1b577560168ff))

## [0.4.6](https://github.com/open-feature/flagd-testbed/compare/v0.4.5...v0.4.6) (2023-11-20)


### Bug Fixes

* race condition if pid too long to kill ([#80](https://github.com/open-feature/flagd-testbed/issues/80)) ([4375630](https://github.com/open-feature/flagd-testbed/commit/4375630a08e62a0e68f77fce2ba162e288e6354b))

## [0.4.5](https://github.com/open-feature/flagd-testbed/compare/v0.4.4...v0.4.5) (2023-11-20)


### Features

* add unstable testbeds ([#77](https://github.com/open-feature/flagd-testbed/issues/77)) ([821c5de](https://github.com/open-feature/flagd-testbed/commit/821c5deb0938ed5bef53e046349a5806d53ee4a0))

## [0.4.4](https://github.com/open-feature/flagd-testbed/compare/v0.4.3...v0.4.4) (2023-09-29)


### Bug Fixes

* zero value gherkin ([12a6651](https://github.com/open-feature/flagd-testbed/commit/12a665196fdaf3d010ddca0f56da1b410cf0e840))

## [0.4.3](https://github.com/open-feature/flagd-testbed/compare/v0.4.2...v0.4.3) (2023-09-21)


### Bug Fixes

* remove otel, handle stream close ([#70](https://github.com/open-feature/flagd-testbed/issues/70)) ([30473e6](https://github.com/open-feature/flagd-testbed/commit/30473e6aba34d02162e803bea451efa1a360e95a))

## [0.4.2](https://github.com/open-feature/flagd-testbed/compare/v0.4.1...v0.4.2) (2023-09-19)


### Features

* add evaluator support in sync ([#68](https://github.com/open-feature/flagd-testbed/issues/68)) ([9c6fed0](https://github.com/open-feature/flagd-testbed/commit/9c6fed06cc5bd7803ae69ec0f0bfb6fc9c0b18e4))

## [0.4.1](https://github.com/open-feature/flagd-testbed/compare/v0.4.0...v0.4.1) (2023-09-18)


### Bug Fixes

* update to flagd 0.6.6 ([7e92313](https://github.com/open-feature/flagd-testbed/commit/7e92313ff3255a0248ab23e8b1b47d9d5c5e0915))

## [0.4.0](https://github.com/open-feature/flagd-testbed/compare/v0.3.2...v0.4.0) (2023-09-14)


### ⚠ BREAKING CHANGES

* update fractional test data for 32bit murmur3 ([#65](https://github.com/open-feature/flagd-testbed/issues/65))

### Bug Fixes

* update fractional test data for 32bit murmur3 ([#65](https://github.com/open-feature/flagd-testbed/issues/65)) ([bbba763](https://github.com/open-feature/flagd-testbed/commit/bbba7635f5921e98474ff6a3551ed20ca5d02d8c))

## [0.3.2](https://github.com/open-feature/flagd-testbed/compare/v0.3.1...v0.3.2) (2023-09-08)


### Bug Fixes

* various gherkin fixes ([#59](https://github.com/open-feature/flagd-testbed/issues/59)) ([4b1ed83](https://github.com/open-feature/flagd-testbed/commit/4b1ed83d6251a6feae5cb10d7cd5e1f5b96c00d3))

## [0.3.1](https://github.com/open-feature/flagd-testbed/compare/v0.3.0...v0.3.1) (2023-09-07)


### Features

* flagd gherkin suite and flags ([#54](https://github.com/open-feature/flagd-testbed/issues/54)) ([81cb78b](https://github.com/open-feature/flagd-testbed/commit/81cb78ba051da86add66ca385fa7c540f340e117))

## [0.3.0](https://github.com/open-feature/test-harness/compare/v0.2.6...v0.3.0) (2023-09-01)


### ⚠ BREAKING CHANGES

* remove gherkin, add events support ([#51](https://github.com/open-feature/test-harness/issues/51))

### Features

* dummy sync server ([#53](https://github.com/open-feature/test-harness/issues/53)) ([649c770](https://github.com/open-feature/test-harness/commit/649c77050b80bb1fd414a51077a1cbc423d1cfe3))
* remove gherkin, add events support ([#51](https://github.com/open-feature/test-harness/issues/51)) ([335f89e](https://github.com/open-feature/test-harness/commit/335f89e6181303a7d26fdbf9c366aea850348abf))

## [0.2.6](https://github.com/open-feature/test-harness/compare/v0.2.5...v0.2.6) (2023-02-24)


### Features

* increase sleep in caching tests from 250ms to 1000ms ([#44](https://github.com/open-feature/test-harness/issues/44)) ([a07c1d0](https://github.com/open-feature/test-harness/commit/a07c1d0496d3c53edad50748f0b6d421d51598a9))

## [0.2.5](https://github.com/open-feature/test-harness/compare/v0.2.4...v0.2.5) (2023-02-24)


### Features

* increase sleep in caching tests from 100ms to 250ms ([#42](https://github.com/open-feature/test-harness/issues/42)) ([455b612](https://github.com/open-feature/test-harness/commit/455b6126692d1264726797e3b7e727d7302b90d0))

## [0.2.4](https://github.com/open-feature/test-harness/compare/v0.2.3...v0.2.4) (2023-02-24)


### Features

* increase sleep in caching tests from 50ms to 100ms ([#40](https://github.com/open-feature/test-harness/issues/40)) ([5baf0cc](https://github.com/open-feature/test-harness/commit/5baf0cc4b768652da77431cb38def588ba70a0fd))

## [0.2.3](https://github.com/open-feature/test-harness/compare/v0.2.2...v0.2.3) (2023-02-24)


### Features

* semanticCommitType set to feat to create releases from flagd upgrades ([#37](https://github.com/open-feature/test-harness/issues/37)) ([84f821c](https://github.com/open-feature/test-harness/commit/84f821ca5f575d3c501a40b4efbf0918b3d34196))
* symlink to testing-flags.json ([#39](https://github.com/open-feature/test-harness/issues/39)) ([147487e](https://github.com/open-feature/test-harness/commit/147487e69d19ef8098942d14ddbf860a2587d366))

## [0.2.2](https://github.com/open-feature/test-harness/compare/v0.2.1...v0.2.2) (2023-01-26)


### Bug Fixes

* change second Given to And ([#28](https://github.com/open-feature/test-harness/issues/28)) ([13d5bd5](https://github.com/open-feature/test-harness/commit/13d5bd50a542c7cc1c297d022438af4c47e19b58))

## [0.2.1](https://github.com/open-feature/test-harness/compare/v0.2.0...v0.2.1) (2023-01-12)


### Bug Fixes

* properly set the version used for the image tag ([#26](https://github.com/open-feature/test-harness/issues/26)) ([8f983aa](https://github.com/open-feature/test-harness/commit/8f983aaf5d8267fcd3c0746ad826a1a85586ad79))

## [0.2.0](https://github.com/open-feature/test-harness/compare/v0.1.0...v0.2.0) (2023-01-12)


### ⚠ BREAKING CHANGES

* amend caching scenarios to check that cache is not just being purged ([#20](https://github.com/open-feature/test-harness/issues/20))

### Features

* amend caching scenarios to check that cache is not just being purged ([#20](https://github.com/open-feature/test-harness/issues/20)) ([8683403](https://github.com/open-feature/test-harness/commit/8683403ed2349ed2ee52796e8e0b156cb7b24f31))

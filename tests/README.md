# Offline regression tests

Install Python 3 and the [standalone Luau CLI](https://github.com/luau-lang/luau/releases)
(tested with 0.750). Run from the repository root:

    bash tests/check.sh

If Luau is not on your PATH, use `LUAU=/path/to/luau bash tests/check.sh`.

The runner parses the original Luau scripts and exercises ground, career, card,
badge, and runtime tests with in-memory Roblox mocks. The runtime tests drive
the actual match callbacks, including Play On, shot resolution, half-time,
and full time. They do not validate Roblox rendering, touch/controller input,
asset delivery, or live DataStore calls. Use Studio and real hardware for those.

# Build script for Ardour on macOS

Here's a quick and dirty script for automatically building Ardour on
macOS/ARM64. It has been tested with the following configuration:

* MacBookPro18,3 (14" M1 Pro), native and VM
* macOS 27.2.1
* Ardour 9.11
* Homebrew repositories as of December 3rd, 2026

The general intent is to create an application bundle that for all intents and
purposes functions like the official build, and leave no trash on your machine.
However there are a couple of limitations:

* The binaries are self-signed and not notarized. It should work just fine on
  the machine that was used to build it - on other machines it will need the
  ``xattr -cr`` trick to bypass the Gatekeeper check.

* Dependency libraries are taken from Homebrew. Some are in different versions
  compared to what the official build uses, which may or may not pose problems.

* Binaries from Homebrew target the running OS version, so the resulting
  bundle will most likely **NOT** work on any macOS version older than the one
  it was built on.

## Usage

Open a terminal and run ``./ardour-build-macos.sh``. If it complains about
``sudo`` access, run something like ``sudo ls`` and try again. The script will:

* Create a new temporary Homebrew prefix in ``/opt/ardbrew`` (it needs ``sudo``
  to create that directory); your existing Homebrew installation, if any, will
  be left untouched.

* Download all the dependencies, and Ardour's code repository.

* Apply some minor patches that make this build feasible.

* Build Ardour.

  * The final phase interacts with Finder to control appearance of the ``*.dmg``
    installer, so you may get a permission dialog at that point, and some
    windows will flash.

* Move the resulting ``*.dmg`` file to the directory from which the script was
  called.

* Remove the temporary Homebrew prefix.

  * You may be asked for your password here, because it needs ``sudo``.

With a reasonably fast Internet connection, and an M1 Pro machine, everything
should take about 10-15 minutes.

Then install Ardour from that ``*.dmg`` file like you would do with an official
build.

## Disclaimers

This is provided with no warranties whatsoever. Don't harrass Ardour developers
if something doesn't work for you - if you need their support, go pay for the
official build. The script is free to use however you like, with or without
attribution, you can treat it as [public
domain](https://en.wikipedia.org/wiki/Public_domain),
[CC0](https://creativecommons.org/publicdomain/zero/1.0/) or
[WTFPL](https://www.wtfpl.net/about/), whatever is the most convenient or
legally appropriate for you.

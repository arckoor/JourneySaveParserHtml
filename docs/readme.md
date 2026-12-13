# Journey Save Parser


## Official Links
<ul>
	<li><a href="https://parser.journey-ga.me/">Parser</a></li>
	<li><a href="https://parser.journey-ga.me/stats/">Statistics</a></li>
	<li><a href="https://parser.journey-ga.me/editor/">Editor</a></li>
	<li><a href="https://parser.journey-ga.me/about/">About</a></li>
</ul>

## Parser

[Journey](https://thatgamecompany.com/journey/) is a video game made by [ThatGameCompany](https://thatgamecompany.com/).

This game does not contain any conventional communication means, instead players have to rely on their movement and [chirps](https://journey.fandom.com/wiki/Chirp) alone.

At the end of a playthrough the game reveals the companions a player has been traveling with in form of the CMATW (Companions Met Along The Way) screen.

![imageOfTheCmatwScreen](./visualGuide.png)

This project emulates said CMATW screen to give players the ability to look up their companions mid-Journey in order to enable greater cooperation.
This works by extracting the necessary values from the save file of the game (SAVE.BIN) and parsing it. An explanation of the SAVE.BIN file can be found [here](https://journey.fandom.com/wiki/Guide:_PC_version_-_Companions_Met_Along_the_Way_Problems#Steam_-_SAVE.BIN).

The parser also differentiates between past and current Journeys and groups companions accordingly.

![CMATW project](./cmatw.png)

## Editor and Statistics

The project also contains an editor, that allows players to edit certain values in their save file for greater freedom when playing. Players are asked to show consideration towards fellow companions and should not abuse the editor or attempt to ruin the game for others.
The editor has drawn inspiration as well as offsets from [this](https://github.com/zackmichaels5/Journey-Save-Editor) project.

The Statistics page displays all currently known information that can be extracted from a given SAVE.BIN (Companion data is not included, as it is already shown in the Parser).

## Development
Using the [nix](https://nixos.org/download/) package manager is recommended.
Enter a devshell with `nix develop`, or use [nix-direnv](https://github.com/nix-community/nix-direnv).
Use `pnpm install` to install all dependencies, and `pnpm dev` to start a development server.
The distribution version can be built using `nix build`, the resulting nix store path should be used directly within a reverse proxy, e.g. for Caddy
```nix
services.caddy = {
  virtualHosts."parser.journey-ga.me".extraConfig = ''
    encode
    root * ${inputs.journey-save-parser.packages.${system}.default}
    file_server
  '';
};
```
You can use the `PLACEHOLDER.BIN` file provided in `/docs` to test your changes.

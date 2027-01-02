# Community

Free Community Service that runs on any [TAG Neuron(R)](https://lab.tagroot.io/Documentation/Index.md). Allows anyone with a 
[TAG ID](https://github.com/Trust-Anchor-Group/IdApp) to create posts and reply to posts. Viewing, linking to and browsing posts 
and topics is free for all.

## Installable Package

The Community service has been made into a package that can be downloaded and installed on any 
[TAG Neuron](https://lab.tagroot.io/Documentation/Index.md). To create a package, that can be distributed or installed, you begin by creating 
a *manifest file*. This repository contains a manifest file called `Community.manifest`. It defines the content files included in the package. 
You then use the `Waher.Utility.Install` and `Waher.Utility.Sign` command-line tools in the [IoT Gateway](https://github.com/PeterWaher/IoTGateway) 
repository, to create a package file and cryptographically sign it for secure distribution across the Neuron network.

The Community service is published as a package on TAG Neurons. If your Neuron is connected to this network, you can install the
package using the following information:

| Package information                                                                                                              ||
|:-----------------|:---------------------------------------------------------------------------------------------------------------|
| Package          | `TAG.Community.package`                                                                                        |
| Installation key | `lvjLkLgB9hZHQlMDefA0kKGyUz4wRdp/naej/k7NWoERjN1NomKIEWepmyBC4BV6PRQzuFDQ9x4Ace9537c7f09aef76f6b3efc53f0cf132` |
| More Information |                                                                                                                |

## Themes

The package also contains twenty themes, made for communities of different kinds. As with other themes, all web pages on the Neuron can use
them, not only the pages of the Community service.

| Theme                                                      | Made for                                           | Appearance                                                  |
|:-----------------------------------------------------------|:---------------------------------------------------|:------------------------------------------------------------|
| [Breadboard](Root/Themes/Breadboard/Breadboard.png)        | Electronics, sensors, makers and technical support | Ivory board with holes, and wires in five colors            |
| [Phosphor](Root/Themes/Phosphor/Phosphor.png)              | Administrators, operators, logs and script         | Amber letters on a dark terminal                            |
| [Metro Line](Root/Themes/MetroLine/MetroLine.png)          | Road maps, releases, and users of a product        | Posts are stations on a line, and replies stops on a branch |
| [Litmus](Root/Themes/Litmus/Litmus.png)                    | Research, testing and methods                      | White paper, violet ink, and the colors of the pH scale     |
| [Shortwave](Root/Themes/Shortwave/Shortwave.png)           | Radio, antennas and networks                       | Walnut cabinet with a lit dial                              |
| [Beehive](Root/Themes/Beehive/Beehive.png)                 | Open source and volunteers                         | Honey, wax and hexagons                                     |
| [Flight Deck](Root/Themes/FlightDeck/FlightDeck.png)       | Drones, aviation and operations in real time       | Dark panels, instruments, and an artificial horizon         |
| [Clockwork](Root/Themes/Clockwork/Clockwork.png)           | Automation, robotics and precision mechanics       | Enamel, blued steel, and gears of brass                     |
| [Heat Map](Root/Themes/HeatMap/HeatMap.png)                | Sensors, measurements and data analysis            | Dark indigo, and the colors of a thermal camera             |
| [Solar Farm](Root/Themes/SolarFarm/SolarFarm.png)          | Energy, climate and sustainable building           | Sun, green fields and blue panels                           |
| [Candlestick](Root/Themes/Candlestick/Candlestick.png)     | Traders, analysts, markets and risk                | Dark chart with green and red candles                       |
| [Marble Hall](Root/Themes/MarbleHall/MarbleHall.png)       | Banks, foundations, funds and cooperatives         | Light and green marble, with fine lines of brass            |
| [Double Entry](Root/Themes/DoubleEntry/DoubleEntry.png)    | Accounting, tax and auditing                       | Ledger sheets on green-bar paper                            |
| [Mint](Root/Themes/Mint/Mint.png)                          | Tokens, payments and digital wallets               | Fresh green, and coins of copper                            |
| [Piggy Bank](Root/Themes/PiggyBank/PiggyBank.png)          | Savings, personal finance and families             | Soft pink and round shapes                                  |
| [Closing Bell](Root/Themes/ClosingBell/ClosingBell.png)    | News, analysis and long texts                      | Apricot newspaper with a punched tape                       |
| [Pinstripe](Root/Themes/Pinstripe/Pinstripe.png)           | Partners, customers and professional networks      | Navy cloth and a burgundy tie                               |
| [Launch Pad](Root/Themes/LaunchPad/LaunchPad.png)          | Start-ups, founders and crowdfunding               | A rocket that leaves the ground at dusk                     |
| [Cargo](Root/Themes/Cargo/Cargo.png)                       | Transport, trade and supply chains                 | Containers in four colors below a crane                     |
| [Auction House](Root/Themes/AuctionHouse/AuctionHouse.png) | Collectors, unique tokens, art and valuables       | Red velvet and gilded frames                                |

You select a theme on the *Theme* page (`/Settings/Theme.md`) of the Neuron. If the Neuron has alternative domain names, each domain can
have its own theme. Open the page using the domain name whose theme you want to change. Since each domain also has its own posts, one
Neuron can host several communities that look different.

**Note**: The Neuron only searches for themes when it starts. Restart it after installing the package, to be able to select the new themes.

## MCP Server

The package also contains an [MCP server](https://modelcontextprotocol.io/), defined in the file `MCP/Models/Community.mcp`. It lets AI
assistants, and other MCP clients, search for posts and replies, in the same way as people do on the search page of the service. They can
also publish and change posts and replies, for their authors.

| Property   | Value                                                                                                |
|:-----------|:-----------------------------------------------------------------------------------------------------|
| Address    | `/MCP/Community`. Open it in a browser to see a description of the server.                           |
| Tools      | `QuickLogin`, `CommunitySearch`, `CreateArticle`, `UpdateArticle`, `CreateReply` and `UpdateReply`   |
| Login      | With a digital identity. No user, role or privilege is necessary.                                    |

Clients can connect without logging in. To search, they log in with a digital identity, in the same way as people do on the site: The tool
`QuickLogin` returns a code. The owner of the identity signs it, for instance by scanning it with an app. The login then belongs to the MCP
session. To write, a client needs a login of its own for each new post or reply, or for each one it changes. It can only change posts and
replies that it has published itself, using the same account. The owner of the identity sees what the login permits, before signing.
Operators of the Neuron are notified when a post is added, updated or deleted, also when an assistant adds or updates it. They are also
notified when an assistant adds or updates a reply, but not when people do so on the site. The instructions of the server describe how
clients log in and write. The tools are described on the page about the
[Community server](https://lab.tagroot.io/Documentation/Neuron/Mcp/Community.md), and how to connect assistants on the page about
[MCP servers](https://lab.tagroot.io/Documentation/Neuron/Mcp/Introduction.md). If the Neuron has alternative domain names, the server
only returns posts and replies of the domain name used in its address.

## Development

The community service runs on any [IoT Gateway Host](https://github.com/PeterWaher/IoTGateway). This includes the
[TAG Neuron(R)](https://lab.tagroot.io/Documentation/Index.md), The IoT Gateway itself, or [Lil'Sis'](https://lils.is/), 
which you can run on your local machine. To simplify development, once the project is cloned, add a `FileFolder` reference
to your repository folder in your [gateway.config file](https://lab.tagroot.io/Documentation/IoTGateway/GatewayConfig.md). 
This allows you to test and run your changes immediately, without having to synchronize the folder contents with an external 
host, or go through the trouble of generating a distributable software package just for testing purposes.

Example:

```
<FileFolders>
  <FileFolder webFolder="/Community" folderPath="C:\My Projects\Community\Root\Community"/>
</FileFolders>
```

**Note**: Once file folder reference is added, you need to restart the IoT Gateway service for the change to take effect.

You will also need to copy the `Community.config` file to the Program Data folder of the gateway, to initialize the database, 
indexes and full-text-search functions, and then restart the gateway. This configuration file contains initialization script
that needs to be executed before the service can function properly.

Copy the file `MCP\Models\Community.mcp` to the `MCP\Models` folder in the Program Data folder of the gateway, to make the MCP server
available. The gateway detects when the file is added or changed. You do not need to restart it.

Texts written by users are checked, both when they are stored and when they are shown. The functions doing this are available in
`Community.script` and `CheckText.script`, in the `Root\Community` folder. Use them in new pages and services that receive or show such texts.

Themes are not found through file folder references. To test a theme during development, copy its folder from `Root\Themes` to the
`Root\Themes` folder in the Program Data folder of the gateway, and then restart the gateway.

## Solution File

A Visual Studio solution file, with references to the files and folders of this repository, is available: `Community.sln`.

## Main Page

The main page of the community service is `/Community/Index.md`.

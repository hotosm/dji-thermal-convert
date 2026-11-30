# Convert DJI thermal photos for OpenDroneMap

Want to make a heat map from a DJI flight? This tool uses DJI's Thermal SDK
to turn the sensor data inside each thermal JPEG into a TIFF that OpenDroneMap
(ODM) can stitch into a map. Each pixel stores a temperature in °C as a
32-bit float. The TIFFs keep the GPS, camera and gimbal details and get the
`LWIR` tag ODM expects.

Run it on its own with Docker or use it to prepare photos for
[ScaleODM](https://github.com/hotosm/ScaleODM) and
[Drone Tasking Manager](https://github.com/hotosm/drone-tm).

## Convert a flight

Put the photos from one flight in a folder called `flight` and run this from
the parent folder. The TIFFs go into `flight/thermal`.

```bash
docker run --rm -v "$PWD/flight:/data" ghcr.io/hotosm/dji-thermal-convert \
    --ambient 27 --humidity 80 --reflection 27 --distance 100 --emissivity 0.95 \
    /data /data/thermal
```

Keep the `_T` or `_R` at the end of each thermal photo's name. The converter
looks for these names in the input folder and accepts `.jpg` and `.jpeg` in
any case. It skips wide photos such as `DJI_0001_W.JPG`.

> [!WARNING]
> Use one thermal camera model per run and build a separate map for each
> model. If you set `--distance`, the converter uses the first photo to look
> up the camera's range. A Mavic 3T accepts 1–25 m and an H30T accepts 1–300 m.

The converter reports failed photos on stderr and carries on. You get an
error exit code if none convert.

### Which settings should I use?

Use measurements from your flight if you have them. For any setting you leave
out, DJI's software uses the value saved in each photo. That may be the app
default.

| Option | What to enter |
|---|---|
| `--ambient` | Air temperature during the flight (°C). This has the biggest effect on the Mavic 3T Advanced. A 1 °C change shifts the result by about 0.2 °C. The Mavic 3T ignores this setting. |
| `--humidity` | Relative humidity during the flight (%). |
| `--reflection` | Temperature of the surroundings reflected by the surface (°C). Start with the air temperature if you haven't measured it. On the Mavic 3T, a 1 °C change shifts the result by about 0.25 °C. The effect is smaller on the 3T Advanced. |
| `--distance` | Distance to the surface (m). For a straight-down photo, use the height above the surface you are mapping. The converter keeps the value within the camera's range, so 100 m becomes 25 m on a Mavic 3T. A Mavic 3T Advanced accepts up to 300 m. |
| `--emissivity` | How well the surface emits heat, on a scale from 0 to 1. For mixed urban surfaces, 0.95 is a common starting point. |

If you need to check temperature accuracy, include targets on the ground and
measure their surface temperature during the flight.

### Stitch the TIFFs in ODM

Leave `--radiometric-calibration` off because the pixels are already in °C.
Turn on `--texturing-skip-global-seam-leveling` to keep ODM from adjusting
temperatures where photos meet.

ODM stitches photos by matching the same features in overlapping photos.
Buildings, trees and slopes give it plenty to match. An entirely flat,
even area may not, and ODM can then fail with "0 partial reconstructions".

## Build and test

```bash
docker build --target test .
docker build --target release -t dji-thermal-convert .
```

The test build converts sample photos from DJI. Release images are available
as `ghcr.io/hotosm/dji-thermal-convert:<version>` for Linux x86_64. On ARM,
add `--platform linux/amd64` to `docker run` to emulate x86_64, which DJI's
SDK requires on Linux.

## DJI Thermal SDK licence

The build downloads DJI Thermal SDK v1.9 and checks its SHA-256 checksum.
The release image includes the files needed to run `dji_irp` and copies DJI's
licence file to `/opt/dji-tsdk/License.txt`. The source repo contains the
converter and build instructions.
[DJI Thermal SDK](https://www.dji.com/downloads/softwares/dji-thermal-sdk)

DJI licenses `dji_irp` under MIT. Its conversion libraries come under DJI's
SDK End User Licence Agreement (EULA). The EULA limits redistribution to
compiled libraries shipped as part of an application and restricts changes
and reverse engineering. The converter runs the unmodified DJI tool as a
separate command. The source includes DJI's copyright notice.
[DJI SDK EULA](https://developer.dji.com/policies/eula/)

This repo's code is licensed under AGPL-3.0. DJI's SDK files keep their own
licences. [Repo licence](./LICENSE.md)

## Credits

- The conversion follows methodology in [Thermal-Tools](https://github.com/uav4geo/Thermal-Tools)
  and builds on the [Freetown UHI scripts](https://github.com/hotosm/freetown-uhi).
- `raw2tiff` writes the TIFFs. [libtiff](https://libtiff.gitlab.io/libtiff/)
- ExifTool copies the metadata. [ExifTool](https://exiftool.org)

# dji-thermal-convert

Turn DJI thermal photos into TIFFs that OpenDroneMap (ODM) can stitch into a
thermal map. Each TIFF has one band of float32 values in °C. It keeps the GPS,
camera and gimbal details from the photo and adds the `LWIR` tag ODM needs.

## Why a separate tool?

DJI thermal JPEGs (R-JPEGs) have raw sensor data inside. We use
DJI's Thermal SDK to turn that data into temperatures before sending the
images to ODM.

The converter runs on its own with Docker and is designed to run as a
preprocessing step for ScaleODM and Drone Tasking Manager.
[ScaleODM](https://github.com/hotosm/ScaleODM) ·
[Drone Tasking Manager](https://github.com/hotosm/drone-tm)

## Convert a flight

Put the photos from one flight in a folder called `flight` and run this from
the parent folder. The TIFFs go into `flight/thermal`.

```bash
docker run --rm -v "$PWD/flight:/data" ghcr.io/hotosm/dji-thermal-convert \
    --ambient 27 --humidity 80 --reflection 27 --distance 100 --emissivity 0.95 \
    /data /data/thermal
```

The converter searches for JPEGs ending in `_T` or `_R` in the input folder.
Both `.jpg` and `.jpeg` work, in either case. Keep those suffixes if you rename
the files. Wide photos such as `*_W.JPG` are skipped.

> [!WARNING]
> **Use one thermal camera model per run.** The converter reads the allowed
> distance from the first photo. A Mavic 3T accepts 1–25 m, while an H30T
> accepts 1–300 m. Keep imagery from different models in separate orthophotos.

The converter lists failed images on stderr and keeps going. It exits with
an error if none convert.

### Which settings should I use?

If you leave a setting out, the SDK uses the value stored in each photo. That
might just be the app default. Use values from your flight instead if you have them.

| Option | What to enter |
|---|---|
| `--ambient` | Air temperature during the flight (°C). |
| `--humidity` | Relative humidity during the flight (%). |
| `--reflection` | Reflected temperature (°C). Air temperature is a starting point if you haven't measured it. On the Mavic 3T, this setting can make a big difference. |
| `--distance` | Distance to the surface (m). For a straight-down shot, use the height above the surface. The converter clamps this to the camera's range, so 100 m becomes 25 m on a Mavic 3T. |
| `--emissivity` | How well the surface emits heat, on a scale from 0 to 1. For mixed urban surfaces, 0.95 is a common starting point. |

If you need to check temperature accuracy, include targets on the ground and
measure their surface temperature during the flight.

### Stitch the TIFFs in ODM

Leave `--radiometric-calibration` off because the pixels are already in °C.
Turn on `--texturing-skip-global-seam-leveling` to stop ODM adjusting
temperatures across image seams during global seam levelling.

## Build and test

```bash
docker build --target test .
docker build --target release -t dji-thermal-convert .
```

The test build converts photos from the DJI sample dataset. Releases publish
`ghcr.io/hotosm/dji-thermal-convert:<version>` for Linux x86_64 only.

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

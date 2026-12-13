# Prisma PCB v2 — battery reliability and qualification

**Status: draft design sources; not a fabrication release.** The committed KiCad board, Gerbers, ZIP, drawings, website and rendered assembly images still describe v1 until regenerated. Do not order them as v2. Do not merge this change until the gates below are satisfied.

## Failure evidence and scope

Two right halves failed to operate from battery. The first operated via USB; reheating its battery pad destroyed the controller. On the second, JST+ reached the switch, the switch opened/closed correctly, switched positive reached the B+ hole, and JST− reached the B− hole. However, neither JST− nor the B− hole was continuous to the lateral GND of the mounted module. The working left half and a loose Super52840 from the new lot had the expected GND continuity. The loose module's B+ was isolated from GND. Connecting JST− to the actual lateral GND on the right half restored battery operation; the supply was not shorted after the repair.

This establishes an open negative connection at the module interface as the functional failure. It does **not** establish why it occurred exclusively on the right, whether it was alignment, solder wetting, module height, exposed pads, a manufacturing issue, or a combination. The two module lots have different observed battery pad polarities; do not assume a model name or printed polarity is sufficient.

## Electrical design changes

- Keep one reversible board, existing outline, key nets, firmware pinout, JST and switch placement. Do not connect both mirrored lateral positions permanently to ground.
- Bridge the dedicated ground jumper only on the switch face: left half (module B, switch F), marked GL, JG_L connects X_L13 to GND; right half (module F, switch B), marked GR, JG_R connects X_L2 to GND. On the opposite mount these locations are D1; the inactive ground jumper must be open. Existing D0–D2 jumpers remain unchanged.
- Ground through the lateral castellation is mandatory. The selected B− hole can provide redundant ground if correctly soldered, but a missing hidden B− joint no longer prevents battery operation.
- Both battery selector rows remain available for either module. Use the actual positive pad location: +MID for the pad toward the middle, +USB toward the USB connector. Bridge both pairs of the chosen row on the switch face only. Never close both rows.
- Expose BAT+ (TP1, unswitched), VBAT (TP2, switched) and GND (TP3) on both faces. These pads are for measurements, and TP2 is an alternative switched-positive wire landing point. Do not connect B+ to TP1: this would bypass the switch.
- Mark the PCB PRISMA V2 on both faces. The new ground jumpers and test pads are outside the module footprint; confirm copper, legend, plate and case clearance before fabrication.

## Geometry: resolve the right-only failure before ordering

The previous module dimensions came from photos rather than a controlled drawing or measurements of these actual revisions. The 0.6 mm battery drill and 0.96 mm land have a 0.18 mm annular ring. Enlarging or shifting them without new measurements may expose the unused mirrored hole to a GPIO pad on the other orientation. The current geometry is deliberately retained in the generator pending physical measurement; it is not a verified v2 solution for the positive joint.

With a loose module and an unsoldered v1 board (and then with a v2 1:1 print or prototype):

1. Identify actual B+ and B− using continuity to lateral GND, with battery and USB removed. Record the lot, photos of both sides with a scale, actual pad extents and edge pin pitch. Measure B+ and B− positions relative to the edge castellations/USB end, USB legs, nearby GPIO and reset/GND pads. Do the same for the original lot and XIAO if available; do not infer their dimensions from the new lot.
2. Place the **same** loose module on each face with all 14 castellations aligned. Inspect through the boxed holes from the other face using backlighting and magnification. Photograph each orientation, record how much of each drill is covered by its intended pad, and confirm that the module rests flat and USB legs fit. Compare the right and left assemblies; inspect unintended mirrored holes for overlap with other exposed module pads. Verify the actual fabricated board against the source, not just the nominal mirror transform.
3. If a battery hole is not fully inside its intended contact over the measured placement and manufacturing tolerance, or an unused hole can touch an unrelated GPIO/metal, revise the geometry and routing before release. Prefer a robust land/drill/slot only when all tolerances, annular ring and opposite-face isolation are satisfied. Require the fabricator's acceptance if using a minimum annular ring. Document numerical clearances and repeat the overlay for both module types and faces. Do not blindly enlarge the drill or heat a mounted controller to compensate.
4. Qualify an alternative positive connection. One candidate is pre-attaching a fine solid tinned lead to the actual B+ pad of an unmounted module, threading it through the matching existing plated hole as the module is placed, then soldering from the switch face; confirm the lead and solder do not lift the controller or contact adjacent pads. This avoids relying on wetting through 1.6 mm of PCB. If using a separate insulated pigtail to TP2, qualify routing, insulation and mechanical clearance; preserve the switch and correct selector. Never force the module or leave a conductor under it that can short a nearby pad. Neither assembly technique is considered qualified until tested with real parts.
5. Test the added jumper's solder height and test pad accessibility against the existing plate/base. Update the mechanical relief only if required; keep the outer envelope unchanged.

## Assembly and acceptance (v2 only)

Before fitting a module, bridge the three D0–D2 jumpers, the correct selector row, and the one GL (left) or GR (right) ground jumper on the switch face. Verify every chosen bridge and verify that the inactive GND jumper and other selector row remain open. Dry-fit the module and pre-tin the required pads. Solder the castellations and the qualified B+ connection; a B− joint is optional redundancy. Do not reheat a hidden contact repeatedly. With battery and USB disconnected:

| Measurement | Expected |
|---|---|
| JST− to actual lateral MCU GND | Low resistance, continuity |
| Selected B− hole to JST− | Continuity on PCB |
| Selected B+ hole to TP2 | Continuity on PCB |
| TP1 to TP2 with switch ON | Continuity |
| TP1 to TP2 with switch OFF | Open |
| TP2 to GND | No persistent short; allow capacitance to settle |
| Inactive D1 GPIO to GND, with key released | No unintended hard short |

Continuity to the B+ hole alone is not proof of a connection to the module. With a polarity-verified protected 1S pack and USB disconnected, check TP1/TP2 voltages, the MCU's regulated 3V3, Bluetooth/key operation and switch on/off. Disconnect immediately for unexpected heating or voltage collapse. Test USB operation separately. Qualify charging with the actual module revision and battery rating before closing the case. Test both halves for both supported polarities; include power/charge, keys and reset. Document exact module revisions and physical evidence. An intentionally omitted B− joint must not prevent battery operation.

### Existing v1 repair (physically demonstrated)

With battery and USB removed, verify B− to lateral GND on an unmounted module of the same revision. If the PCB B− hole reaches JST− but the module's lateral GND does not, connect JST− to the **actual** lateral GND with a short insulated 28–30 AWG wire. Confirm that this is the correct castellation for the populated face; the mirrored location is a GPIO. Confirm JST−/GND continuity and absence of a persistent B+/GND short before reconnecting a verified battery. Insulate and secure the wire, check enclosure clearance. This restored the tested right half. It does not repair an open B+ connection. Do not repeat hidden-pad reheating after a failed joint.

## Digital regeneration and release gate

On a local checkout with the repository's Python requirements, KiCad 9/podman, Java 25 and the project's Freerouting 2.x jar:

```sh
FREEROUTING=/absolute/path/to/freerouting.jar ./route.sh
./kicad.sh python3 check_pcb.py
python3 check_fit.py
./fab.sh
python3 vrml.py
python3 scene.py
./kicad.sh python3 render_boards.py
./render.sh
python3 page.py
```

- [ ] Physical overlay and geometry assessment above, both orientations and supported modules; adjust footprint and reroute as needed.
- [ ] Route both layers, zero DRC errors and zero unconnected items; review all warnings, particularly legend/mask and copper clearance. The updated scripts now reject stale v1 net topology and invalid routing instead of just printing errors.
- [ ] Check exact per-face selector, GND jumper, test points, and assembled connectivity with switch open/closed and the B− joint present/absent. Confirm firmware overlays and unchanged pinout.
- [ ] Check enclosure/plate and wire clearance; update relief only if necessary.
- [ ] Refresh generated footprint library, routed KiCad board, fabrication ZIP and 1:1 prints. Review the actual Gerbers/drills for both faces, revision text and selected hole sizes. Update all relevant renders/website and build instructions. Keep previous fabrication files explicitly labelled v1 if retained.
- [ ] Fabricate a small v2 prototype run only after geometry and digital checks. Test both halves independently on battery and USB, including power switch, key matrix, reset and charging. Do not declare v2 production validated until physical acceptance succeeds.

The development PR implements source-level power topology, test-point footprints, net audits, and export guards; the current environment cannot run KiCad/Freerouting or inspect the real parts. No v2 board or Gerber is claimed ready. A local agent can perform the digital regeneration; the owner must supply actual module/PCB measurements and physical qualification.

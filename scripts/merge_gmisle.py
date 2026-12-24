#!/usr/bin/env python3
"""Merge a converted GM Isle region into an OTBM map.

Source map:
https://github.com/djowww/antigas-7.4-classic-rpg/blob/a0378520950e009e0338ad1e1b4dd7137da9297d/data/world/map.otbm

The source map is converted to this server's item IDs before this script is run.
"""

import argparse
import copy
import struct
from pathlib import Path

NODE_START = 0xFE
NODE_END = 0xFF
ESCAPE = 0xFD
OTBM_MAP_DATA = 2
OTBM_TILE_AREA = 4
OTBM_TILE = 5
OTBM_HOUSETILE = 14


class Node:
    __slots__ = ("type", "props", "children")

    def __init__(self, node_type, props, children):
        self.type = node_type
        self.props = props
        self.children = children


def read_tree(path):
    data = Path(path).read_bytes()
    if len(data) < 6 or data[4] != NODE_START:
        raise ValueError(f"{path}: invalid OTBM header")

    root = Node(data[5], bytearray(), [])
    pos = 6
    stack = [root]
    while stack:
        node = stack[-1]
        byte = data[pos]
        pos += 1
        if byte == NODE_START:
            child = Node(data[pos], bytearray(), [])
            pos += 1
            node.children.append(child)
            stack.append(child)
        elif byte == NODE_END:
            node.props = bytes(node.props)
            stack.pop()
        elif byte == ESCAPE:
            node.props.append(data[pos])
            pos += 1
        else:
            node.props.append(byte)
    return data[:4], root


def write_tree(identifier, root):
    out = bytearray(identifier)
    out.append(NODE_START)
    stack = [[root, -1]]
    while stack:
        node, index = stack[-1]
        if index == -1:
            out.append(node.type)
            for byte in node.props:
                if byte in (NODE_START, NODE_END, ESCAPE):
                    out.append(ESCAPE)
                out.append(byte)
            stack[-1][1] = 0
            continue
        if index < len(node.children):
            stack[-1][1] += 1
            out.append(NODE_START)
            stack.append([node.children[index], -1])
            continue
        out.append(NODE_END)
        stack.pop()
    return bytes(out)


def map_data(root):
    for child in root.children:
        if child.type == OTBM_MAP_DATA:
            return child
    raise ValueError("OTBM root has no map data node")


def area_base(area):
    if len(area.props) < 5:
        raise ValueError("tile area has an invalid header")
    return (
        int.from_bytes(area.props[0:2], "little"),
        int.from_bytes(area.props[2:4], "little"),
        area.props[4],
    )


def tile_position(area, tile):
    ax, ay, az = area_base(area)
    if tile.type == OTBM_TILE:
        return ax + tile.props[0], ay + tile.props[1], az
    if tile.type == OTBM_HOUSETILE:
        return ax + tile.props[0], ay + tile.props[1], az
    return None


def in_bounds(position, source_min, source_max):
    x, y, z = position
    return (
        source_min[0] <= x <= source_max[0]
        and source_min[1] <= y <= source_max[1]
        and source_min[2] <= z <= source_max[2]
    )


def item_unique_id(props):
    pos = 2
    while pos < len(props):
        attr = props[pos]
        pos += 1
        if attr == 0:
            break
        if attr == 5:
            if pos + 2 > len(props):
                raise ValueError("invalid unique id attribute")
            return int.from_bytes(props[pos:pos + 2], "little")
        if attr in (4, 10, 22):
            pos += 2
        elif attr in (12, 14, 15, 17, 32, 33):
            pos += 1
        elif attr in (3, 16, 18, 20, 21, 27, 28, 29, 30, 31, 35):
            pos += 4
        elif attr in (6, 7, 19, 24, 25, 26, 34):
            if pos + 2 > len(props):
                raise ValueError("invalid string attribute")
            length = int.from_bytes(props[pos:pos + 2], "little")
            pos += 2 + length
        elif attr == 8:
            pos += 5
        elif attr == 23:
            pos += 4
        else:
            raise ValueError(f"unsupported item attribute: {attr}")
        if pos > len(props):
            raise ValueError("item attribute exceeds item props")
    return None


def set_item_unique_id(props, unique_id):
    pos = 2
    while pos < len(props):
        attr = props[pos]
        pos += 1
        if attr == 0:
            break
        if attr == 5:
            if pos + 2 > len(props):
                raise ValueError("invalid unique id attribute")
            props[pos:pos + 2] = unique_id.to_bytes(2, "little")
            return
        if attr in (4, 10, 22):
            pos += 2
        elif attr in (12, 14, 15, 17, 32, 33):
            pos += 1
        elif attr in (3, 16, 18, 20, 21, 27, 28, 29, 30, 31, 35):
            pos += 4
        elif attr in (6, 7, 19, 24, 25, 26, 34):
            if pos + 2 > len(props):
                raise ValueError("invalid string attribute")
            length = int.from_bytes(props[pos:pos + 2], "little")
            pos += 2 + length
        elif attr == 8:
            pos += 5
        elif attr == 23:
            pos += 4
        else:
            raise ValueError(f"unsupported item attribute: {attr}")
        if pos > len(props):
            raise ValueError("item attribute exceeds item props")
    raise ValueError("item has no unique id attribute")


def reassign_duplicate_uids(target_path, output_path, bounds, old_uid,
                            new_uid_start):
    target_identifier, target_root = read_tree(target_path)
    target_map = map_data(target_root)
    matches = []

    for area in target_map.children:
        if area.type != OTBM_TILE_AREA:
            continue
        for tile in area.children:
            position = tile_position(area, tile)
            if position is None or not in_bounds(position, bounds[0], bounds[1]):
                continue
            for item_node in tile.children:
                if item_unique_id(item_node.props) == old_uid:
                    matches.append((position, item_node))

    matches.sort(key=lambda entry: entry[0])
    if not matches:
        raise ValueError(f"no items with unique id {old_uid} in target bounds")

    for index, (_, item_node) in enumerate(matches):
        unique_id = new_uid_start + index
        if unique_id > 0xFFFF:
            raise ValueError("new unique id range exceeds uint16")
        props = bytearray(item_node.props)
        set_item_unique_id(props, unique_id)
        item_node.props = bytes(props)

    output = write_tree(target_identifier, target_root)
    Path(output_path).write_bytes(output)
    return len(matches)


def replace_item_ids(target_path, output_path, replacements):
    target_identifier, target_root = read_tree(target_path)
    target_map = map_data(target_root)
    replaced = set()

    for area in target_map.children:
        if area.type != OTBM_TILE_AREA:
            continue
        for tile in area.children:
            position = tile_position(area, tile)
            replacement = replacements.get(position)
            if replacement is None:
                continue
            old_id, new_id = replacement
            for item_node in tile.children:
                item_id = int.from_bytes(item_node.props[:2], "little")
                if item_id != old_id:
                    continue
                props = bytearray(item_node.props)
                props[:2] = new_id.to_bytes(2, "little")
                item_node.props = bytes(props)
                replaced.add(position)

    missing = set(replacements) - replaced
    if missing:
        raise ValueError(f"item replacements not found: {sorted(missing)}")

    output = write_tree(target_identifier, target_root)
    Path(output_path).write_bytes(output)
    return len(replaced)


def current_positions(map_node, bounds):
    positions = set()
    for area in map_node.children:
        if area.type != OTBM_TILE_AREA:
            continue
        for tile in area.children:
            position = tile_position(area, tile)
            if position and in_bounds(position, bounds[0], bounds[1]):
                positions.add(position)
    return positions


def merge(source_path, target_path, output_path, source_min, source_max,
          target_origin):
    source_identifier, source_root = read_tree(source_path)
    target_identifier, target_root = read_tree(target_path)
    source_map = map_data(source_root)
    target_map = map_data(target_root)

    target_min = (
        target_origin[0],
        target_origin[1],
        source_min[2],
    )
    target_max = (
        target_origin[0] + source_max[0] - source_min[0],
        target_origin[1] + source_max[1] - source_min[1],
        source_max[2],
    )
    target_positions = current_positions(target_map, (target_min, target_max))
    if target_positions:
        raise ValueError(
            f"target region is not empty: {len(target_positions)} existing tiles"
        )

    dx = target_origin[0] - source_min[0]
    dy = target_origin[1] - source_min[1]
    tiles_by_z = {}
    for source_area in source_map.children:
        if source_area.type != OTBM_TILE_AREA:
            continue
        for source_tile in source_area.children:
            position = tile_position(source_area, source_tile)
            if position is None or not in_bounds(position, source_min, source_max):
                continue

            target_x = position[0] + dx
            target_y = position[1] + dy
            target_z = position[2]
            target_position = (target_x, target_y, target_z)
            if target_position in target_positions:
                raise ValueError(f"duplicate target tile: {target_position}")

            tile = copy.deepcopy(source_tile)
            props = bytearray(tile.props)
            props[0] = target_x - target_origin[0]
            props[1] = target_y - target_origin[1]
            tile.props = bytes(props)
            tiles_by_z.setdefault(target_z, []).append(tile)

    if not tiles_by_z:
        raise ValueError("source region contains no tiles")

    for z in sorted(tiles_by_z):
        area = Node(
            OTBM_TILE_AREA,
            struct.pack("<HHB", target_origin[0], target_origin[1], z),
            tiles_by_z[z],
        )
        target_map.children.append(area)

    output = write_tree(target_identifier, target_root)
    Path(output_path).write_bytes(output)
    return sum(len(v) for v in tiles_by_z.values())


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--source", required=True)
    parser.add_argument("--target", required=True)
    parser.add_argument("--output", required=True)
    parser.add_argument("--source-x", type=int, default=33570)
    parser.add_argument("--source-y", type=int, default=31270)
    parser.add_argument("--source-z", type=int, default=5)
    parser.add_argument("--source-width", type=int, default=91)
    parser.add_argument("--source-height", type=int, default=106)
    parser.add_argument("--source-depth", type=int, default=6)
    parser.add_argument("--target-x", type=int, default=34304)
    parser.add_argument("--target-y", type=int, default=31270)
    args = parser.parse_args()

    source_min = (args.source_x, args.source_y, args.source_z)
    source_max = (
        args.source_x + args.source_width - 1,
        args.source_y + args.source_height - 1,
        args.source_z + args.source_depth - 1,
    )
    count = merge(
        args.source,
        args.target,
        args.output,
        source_min,
        source_max,
        (args.target_x, args.target_y),
    )
    print(f"Merged {count} GM Isle tiles into {args.output}")


if __name__ == "__main__":
    main()

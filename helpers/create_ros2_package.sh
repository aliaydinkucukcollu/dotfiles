#!/usr/bin/env bash
#
# create_ros2_pkg.sh
# Creates a ROS2 C++ (ament_cmake) package template.
#
# Usage:
#   ./create_ros2_pkg.sh <package_name> <absolute_path>
#
# Example:
#   ./create_ros2_pkg.sh my_robot_pkg /home/user/ros2_ws/src

set -euo pipefail

# ---------- argument handling ----------
if [[ $# -ne 2 ]]; then
    echo "Usage: $0 <package_name> <absolute_path_to_create_package>"
    exit 1
fi

PKG="$1"
BASE_DIR="$2"

# Package name: lowercase letters, digits, underscores; must start with a letter
if [[ ! "$PKG" =~ ^[a-z][a-z0-9_]*$ ]]; then
    echo "Error: invalid package name '$PKG'."
    echo "Use lowercase letters, digits and underscores only, starting with a letter."
    exit 1
fi

# Path must be absolute
if [[ "$BASE_DIR" != /* ]]; then
    echo "Error: second argument must be an absolute path (got '$BASE_DIR')."
    exit 1
fi

PKG_DIR="${BASE_DIR%/}/$PKG"

if [[ -e "$PKG_DIR" ]]; then
    echo "Error: '$PKG_DIR' already exists. Aborting to avoid overwriting."
    exit 1
fi

# ---------- directory structure ----------
mkdir -p "$PKG_DIR"/{src,include/"$PKG",launch,config}
touch "$PKG_DIR/include/$PKG/.gitkeep"

# ---------- package.xml ----------
cat > "$PKG_DIR/package.xml" << 'EOF'
<?xml version="1.0"?>
<?xml-model href="http://download.ros.org/schema/package_format3.xsd" schematypens="http://www.w3.org/2001/XMLSchema"?>
<package format="3">
  <name>__PKG__</name>
  <version>0.0.1</version>
  <description>__PKG__ ROS2 C++ package</description>
  <maintainer email="user@example.com">Your Name</maintainer>
  <license>MIT</license>

  <buildtool_depend>ament_cmake</buildtool_depend>

  <depend>rclcpp</depend>
  <depend>sensor_msgs</depend>
  <depend>geometry_msgs</depend>
  <depend>nav_msgs</depend>
  <depend>tf2</depend>
  <depend>tf2_ros</depend>

  <test_depend>ament_lint_auto</test_depend>
  <test_depend>ament_lint_common</test_depend>

  <export>
    <build_type>ament_cmake</build_type>
  </export>
</package>
EOF

# ---------- CMakeLists.txt ----------
cat > "$PKG_DIR/CMakeLists.txt" << 'EOF'
cmake_minimum_required(VERSION 3.8)
project(__PKG__)

# ==============================================================================
# Compiler Options
# ==============================================================================
if(CMAKE_COMPILER_IS_GNUCXX OR CMAKE_CXX_COMPILER_ID MATCHES "Clang")
    add_compile_options(
        -Wall
        -Wextra
        -Wpedantic
    )
endif()

# ==============================================================================
# C++ Standard
# ==============================================================================
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# ==============================================================================
# Dependencies
# ==============================================================================
find_package(ament_cmake REQUIRED)
find_package(rclcpp REQUIRED)
find_package(sensor_msgs REQUIRED)
find_package(nav_msgs REQUIRED)
find_package(geometry_msgs REQUIRED)
find_package(tf2_ros REQUIRED)
find_package(tf2 REQUIRED)

# ==============================================================================
# Executable
# ==============================================================================
add_executable(__PKG___node src/__PKG___node.cpp)
target_include_directories(__PKG___node PUBLIC
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:include>)
ament_target_dependencies(__PKG___node
  rclcpp
  sensor_msgs
  geometry_msgs
  nav_msgs
  tf2
  tf2_ros
)

# ==============================================================================
# Install
# ==============================================================================
install(TARGETS __PKG___node
  DESTINATION lib/${PROJECT_NAME})

install(DIRECTORY include/
  DESTINATION include)

install(DIRECTORY launch config
  DESTINATION share/${PROJECT_NAME})

# ==============================================================================
# Tests
# ==============================================================================
if(BUILD_TESTING)
  find_package(ament_lint_auto REQUIRED)
  ament_lint_auto_find_test_dependencies()
endif()

ament_package()
EOF

# ---------- dummy node (only main) ----------
cat > "$PKG_DIR/src/${PKG}_node.cpp" << 'EOF'
#include <memory>

#include "rclcpp/rclcpp.hpp"

int main(int argc, char ** argv)
{
  rclcpp::init(argc, argv);
  auto node = std::make_shared<rclcpp::Node>("__PKG___node");
  RCLCPP_INFO(node->get_logger(), "__PKG___node started");
  rclcpp::spin(node);
  rclcpp::shutdown();
  return 0;
}
EOF

# ---------- params.yaml ----------
cat > "$PKG_DIR/config/params.yaml" << 'EOF'
# Example parameters for __PKG___node
__PKG___node:
  ros__parameters:
    use_sim_time: false
    # Example parameters (replace with your own)
    frame_id: "base_link"
    odom_frame: "odom"
    publish_rate: 10.0
    enable_debug: false
EOF

# ---------- launch file ----------
cat > "$PKG_DIR/launch/${PKG}.launch.py" << 'EOF'
import os

from ament_index_python.packages import get_package_share_directory
from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument
from launch.substitutions import LaunchConfiguration
from launch_ros.actions import Node


def generate_launch_description():
    pkg_share = get_package_share_directory('__PKG__')
    default_params = os.path.join(pkg_share, 'config', 'params.yaml')

    params_file_arg = DeclareLaunchArgument(
        'params_file',
        default_value=default_params,
        description='Full path to the parameters YAML file',
    )

    node = Node(
        package='__PKG__',
        executable='__PKG___node',
        name='__PKG___node',
        output='screen',
        parameters=[LaunchConfiguration('params_file')],
    )

    return LaunchDescription([
        params_file_arg,
        node,
    ])
EOF

# ---------- LICENSE (MIT) ----------
cat > "$PKG_DIR/LICENSE" << EOF
MIT License

Copyright (c) $(date +%Y) Your Name

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
EOF

# ---------- README.md ----------
cat > "$PKG_DIR/README.md" << 'EOF'
# __PKG__

[![ROS 2](https://img.shields.io/badge/ROS%202-Humble-22314E.svg)](https://docs.ros.org/en/humble/)
[![ROS 2](https://img.shields.io/badge/ROS%202-Jazzy-22314E.svg)](https://docs.ros.org/en/jazzy/)
[![Ubuntu](https://img.shields.io/badge/Ubuntu-22.04-E95420.svg)](https://ubuntu.com/)
[![C++](https://img.shields.io/badge/C%2B%2B-17-blue.svg)](https://en.cppreference.com/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

ROS 2 C++ package (`ament_cmake`).

## Dependencies

- `rclcpp`
- `sensor_msgs`
- `geometry_msgs`
- `nav_msgs`
- `tf2`
- `tf2_ros`

Install them with rosdep from your workspace root:

```bash
rosdep install --from-paths src --ignore-src -r -y
```

## Package Structure

```
__PKG__/
├── CMakeLists.txt
├── LICENSE
├── README.md
├── package.xml
├── config/
│   └── params.yaml
├── include/__PKG__/
├── launch/
│   └── __PKG__.launch.py
└── src/
    └── __PKG___node.cpp
```

## Build

Clone or copy this package into the `src` folder of your ROS 2 workspace, then
build it from the workspace root:

```bash
cd <your_ws>
source /opt/ros/<distro>/setup.bash   # humble or jazzy
colcon build --cmake-args -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
source install/setup.bash
```

To build only this package:

```bash
colcon build --packages-select __PKG__ --cmake-args -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
```

`-DCMAKE_EXPORT_COMPILE_COMMANDS=ON` generates a `compile_commands.json` file
(under `build/__PKG__/`) that can be used by clangd and other C++ tooling.

## Usage

Run the node directly:

```bash
ros2 run __PKG__ __PKG___node
```

Or use the launch file, which loads `config/params.yaml`:

```bash
ros2 launch __PKG__ __PKG__.launch.py
```

Use a custom parameter file:

```bash
ros2 launch __PKG__ __PKG__.launch.py params_file:=/path/to/params.yaml
```

## Parameters

Example parameters are defined in [`config/params.yaml`](config/params.yaml).

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE) for details.
EOF

# ---------- substitute package name placeholder ----------
find "$PKG_DIR" -type f -exec sed -i "s/__PKG__/${PKG}/g" {} +

# ---------- summary ----------
echo "ROS2 package '$PKG' created at: $PKG_DIR"
echo
echo "Structure:"
(cd "$PKG_DIR" && find . -type f | sort | sed 's|^\./|  |')
echo
echo "Build & run:"
echo "  cd <your_ws> && colcon build --packages-select $PKG --cmake-args -DCMAKE_EXPORT_COMPILE_COMMANDS=ON"
echo "  source install/setup.bash"
echo "  ros2 launch $PKG $PKG.launch.py"
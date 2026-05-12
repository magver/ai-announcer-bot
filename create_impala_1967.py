#!/usr/bin/env python3
"""
3D Model Generator for Chevrolet Impala 1967
Generates an OBJ file compatible with Blender
"""

import math
import os

class Impala1967Model:
    def __init__(self):
        self.vertices = []
        self.faces = []
        self.vertex_index = 0
        
    def add_vertex(self, x, y, z):
        """Add a vertex and return its index (1-based for OBJ format)"""
        self.vertices.append((x, y, z))
        self.vertex_index += 1
        return self.vertex_index
    
    def add_face(self, v_indices):
        """Add a face with given vertex indices (should be 1-based)"""
        self.faces.append(v_indices)
    
    def add_quad(self, v1, v2, v3, v4):
        """Add a quad face"""
        self.add_face((v1, v2, v3, v4))
    
    def add_triangle(self, v1, v2, v3):
        """Add a triangle face"""
        self.add_face((v1, v2, v3))
    
    def create_box(self, cx, cy, cz, sx, sy, sz):
        """Create a box centered at (cx, cy, cz) with sizes (sx, sy, sz)"""
        hx, hy, hz = sx/2, sy/2, sz/2
        
        # 8 vertices of the box
        v1 = self.add_vertex(cx - hx, cy - hy, cz - hz)  # bottom-back-left
        v2 = self.add_vertex(cx + hx, cy - hy, cz - hz)  # bottom-back-right
        v3 = self.add_vertex(cx + hx, cy + hy, cz - hz)  # top-back-right
        v4 = self.add_vertex(cx - hx, cy + hy, cz - hz)  # top-back-left
        v5 = self.add_vertex(cx - hx, cy - hy, cz + hz)  # bottom-front-left
        v6 = self.add_vertex(cx + hx, cy - hy, cz + hz)  # bottom-front-right
        v7 = self.add_vertex(cx + hx, cy + hy, cz + hz)  # top-front-right
        v8 = self.add_vertex(cx - hx, cy + hy, cz + hz)  # top-front-left
        
        # 6 faces
        self.add_quad(v1, v2, v3, v4)  # back
        self.add_quad(v5, v6, v7, v8)  # front
        self.add_quad(v1, v5, v8, v4)  # left
        self.add_quad(v2, v6, v7, v3)  # right
        self.add_quad(v4, v3, v7, v8)  # top
        self.add_quad(v1, v2, v6, v5)  # bottom
        
        return v1, v2, v3, v4, v5, v6, v7, v8
    
    def create_cylinder(self, cx, cy, cz, radius, height, segments=16, axis='y'):
        """Create a cylinder"""
        vertices = []
        
        # Create vertices for top and bottom circles
        for i in range(segments):
            angle = 2 * math.pi * i / segments
            if axis == 'y':
                x = cx + radius * math.cos(angle)
                z = cz + radius * math.sin(angle)
                y_top = cy + height/2
                y_bottom = cy - height/2
                vertices.append((x, y_bottom, z))
                vertices.append((x, y_top, z))
            elif axis == 'z':
                x = cx + radius * math.cos(angle)
                y = cy + radius * math.sin(angle)
                z_top = cz + height/2
                z_bottom = cz - height/2
                vertices.append((x, y, z_bottom))
                vertices.append((x, y, z_top))
        
        # Add vertices and store indices
        start_idx = self.vertex_index + 1
        for v in vertices:
            self.add_vertex(*v)
        
        # Create side faces
        for i in range(segments):
            i2 = (i + 1) % segments
            b1 = start_idx + i * 2
            b2 = start_idx + i2 * 2
            t1 = start_idx + i * 2 + 1
            t2 = start_idx + i2 * 2 + 1
            self.add_quad(b1, b2, t2, t1)
        
        # Create top and bottom caps
        if axis == 'y':
            center_bottom = self.add_vertex(cx, cy - height/2, cz)
            center_top = self.add_vertex(cx, cy + height/2, cz)
        else:
            center_bottom = self.add_vertex(cx, cy, cz - height/2)
            center_top = self.add_vertex(cx, cy, cz + height/2)
        
        for i in range(segments):
            i2 = (i + 1) % segments
            b1 = start_idx + i * 2
            b2 = start_idx + i2 * 2
            t1 = start_idx + i * 2 + 1
            t2 = start_idx + i2 * 2 + 1
            if axis == 'y':
                self.add_triangle(center_bottom, b2, b1)
                self.add_triangle(center_top, t1, t2)
            else:
                self.add_triangle(center_bottom, b2, b1)
                self.add_triangle(center_top, t1, t2)
    
    def create_wheel(self, x, y, z, radius=0.35, width=0.25):
        """Create a wheel with tire and rim"""
        # Tire (outer cylinder)
        tire_center = self.vertex_index + 1
        self.create_cylinder(x, y, z, radius, width, segments=24, axis='x')
        
        # Rim (inner cylinder, slightly smaller)
        rim_radius = radius * 0.6
        rim_width = width * 0.9
        self.create_cylinder(x, y, z, rim_radius, rim_width, segments=16, axis='x')
    
    def create_body(self):
        """Create the main body of the Impala 1967"""
        # Car dimensions (in meters, roughly to scale)
        length = 5.4      # ~213 inches
        width = 2.0       # ~79 inches  
        height = 0.5      # body height
        wheelbase = 3.0   # ~119 inches
        
        # Ground clearance
        ground_y = 0.35
        
        # Main chassis/body
        body_center_y = ground_y + height/2
        self.create_box(0, body_center_y, 0, length, height, width)
        
        # Hood section (front)
        hood_length = 1.4
        hood_height = 0.15
        hood_start_z = -width/2 + 0.2
        hood_center_z = hood_start_z + hood_length/2
        self.create_box(-length/2 + hood_length/2, body_center_y + 0.1, 
                       hood_center_z, hood_length, hood_height, hood_length)
        
        # Trunk section (rear)
        trunk_length = 1.2
        trunk_height = 0.2
        trunk_start_z = width/2 - 0.3
        trunk_center_z = trunk_start_z - trunk_length/2
        self.create_box(length/2 - trunk_length/2, body_center_y + 0.15,
                       trunk_center_z, trunk_length, trunk_height, trunk_length * 0.8)
        
        # Cabin/roof section
        cabin_length = 2.2
        cabin_height = 0.55
        cabin_width = width * 0.85
        cabin_center_z = 0
        cabin_y = body_center_y + height/2 + cabin_height/2
        self.create_box(0, cabin_y, cabin_center_z, cabin_length, cabin_height, cabin_width)
        
        # Windshield frame (front of cabin)
        windshield_height = 0.4
        windshield_thickness = 0.08
        self.create_box(-cabin_length/2 + windshield_thickness/2, 
                       cabin_y + 0.1, cabin_center_z,
                       windshield_thickness, windshield_height, cabin_width * 0.9)
        
        # Rear window frame
        self.create_box(cabin_length/2 - windshield_thickness/2,
                       cabin_y + 0.1, cabin_center_z,
                       windshield_thickness, windshield_height * 0.8, cabin_width * 0.85)
        
        # Front bumper
        bumper_thickness = 0.08
        bumper_height = 0.12
        bumper_y = ground_y + 0.15
        self.create_box(-length/2 - bumper_thickness/2, bumper_y, 0,
                       bumper_thickness, bumper_height, width * 0.9)
        
        # Rear bumper
        self.create_box(length/2 + bumper_thickness/2, bumper_y, 0,
                       bumper_thickness, bumper_height, width * 0.9)
        
        # Front grille (characteristic Impala grille)
        grille_width = width * 0.6
        grille_height = 0.25
        grille_z = -width/2 - 0.02
        self.create_box(-length/2 - 0.01, bumper_y + 0.05, grille_z,
                       0.05, grille_height, grille_width)
        
        # Headlights (round, characteristic of 1967 Impala)
        headlight_radius = 0.12
        headlight_y = bumper_y + 0.15
        headlight_z = -width/2 - 0.05
        # Left headlight
        self.create_cylinder(-length/2 + 0.3, headlight_y, -width/2 + 0.3,
                            headlight_radius, 0.08, segments=16, axis='x')
        # Right headlight
        self.create_cylinder(-length/2 + 0.3, headlight_y, width/2 - 0.3,
                            headlight_radius, 0.08, segments=16, axis='x')
        
        # Taillights (horizontal, characteristic of 1967)
        taillight_length = 0.5
        taillight_height = 0.12
        taillight_y = bumper_y + 0.12
        taillight_z = width/2 + 0.02
        # Left taillight
        self.create_box(length/2 - 0.3, taillight_y, -width/2 + 0.4,
                       0.05, taillight_height, taillight_length)
        # Right taillight
        self.create_box(length/2 - 0.3, taillight_y, width/2 - 0.4,
                       0.05, taillight_height, taillight_length)
        
        # Side mirrors
        mirror_size = 0.08
        mirror_y = cabin_y - 0.1
        # Left mirror
        self.create_box(-cabin_length/2 - 0.15, mirror_y, -cabin_width/2 - 0.1,
                       0.05, mirror_size, mirror_size * 1.5)
        # Right mirror
        self.create_box(-cabin_length/2 - 0.15, mirror_y, cabin_width/2 + 0.1,
                       0.05, mirror_size, mirror_size * 1.5)
        
        # Door handles (simplified)
        handle_y = body_center_y + 0.15
        handle_z_offset = width/2 + 0.02
        # Front door handle left
        self.create_box(-0.5, handle_y, -handle_z_offset,
                       0.08, 0.04, 0.15)
        # Rear door handle left
        self.create_box(0.5, handle_y, -handle_z_offset,
                       0.08, 0.04, 0.15)
        # Front door handle right
        self.create_box(-0.5, handle_y, handle_z_offset,
                       0.08, 0.04, 0.15)
        # Rear door handle right
        self.create_box(0.5, handle_y, handle_z_offset,
                       0.08, 0.04, 0.15)
        
        return length, width, wheelbase, ground_y
    
    def create_wheels_positions(self, length, width, wheelbase, ground_y):
        """Create wheels at proper positions"""
        wheel_radius = 0.35
        wheel_width = 0.28
        
        # Wheel positions based on wheelbase
        front_wheel_x = -wheelbase/2
        rear_wheel_x = wheelbase/2
        wheel_z_offset = width/2 - 0.1
        
        # Front left wheel
        self.create_wheel(front_wheel_x, ground_y, -wheel_z_offset, wheel_radius, wheel_width)
        
        # Front right wheel
        self.create_wheel(front_wheel_x, ground_y, wheel_z_offset, wheel_radius, wheel_width)
        
        # Rear left wheel
        self.create_wheel(rear_wheel_x, ground_y, -wheel_z_offset, wheel_radius, wheel_width)
        
        # Rear right wheel
        self.create_wheel(rear_wheel_x, ground_y, wheel_z_offset, wheel_radius, wheel_width)
    
    def create_details(self):
        """Add additional details"""
        # Antenna (radio antenna on rear fender)
        antenna_height = 0.6
        antenna_base_x = 1.5
        antenna_base_z = -0.8
        # Antenna base
        self.create_cylinder(antenna_base_x, 0.5, antenna_base_z, 0.02, 0.05, 
                            segments=8, axis='y')
        
        # Hubcaps/decorative wheel centers
        # (Already included in wheel creation)
        
        # Window panes (simplified as flat planes)
        # Windshield
        windshield_verts = [
            (-1.0, 0.9, -0.7),
            (-1.0, 0.9, 0.7),
            (-0.9, 1.3, 0.65),
            (-0.9, 1.3, -0.65),
        ]
        for v in windshield_verts:
            self.add_vertex(*v)
        vw1 = self.vertex_index - 4
        vw2 = self.vertex_index - 3
        vw3 = self.vertex_index - 2
        vw4 = self.vertex_index - 1
        self.add_quad(vw1, vw2, vw3, vw4)
        
        # Rear window
        rear_window_verts = [
            (1.0, 0.85, -0.6),
            (1.0, 0.85, 0.6),
            (1.05, 1.25, 0.55),
            (1.05, 1.25, -0.55),
        ]
        for v in rear_window_verts:
            self.add_vertex(*v)
        vr1 = self.vertex_index - 4
        vr2 = self.vertex_index - 3
        vr3 = self.vertex_index - 2
        vr4 = self.vertex_index - 1
        self.add_quad(vr1, vr2, vr3, vr4)
        
        # Side windows (left)
        side_window_l_verts = [
            (-0.8, 0.9, -0.85),
            (0.8, 0.9, -0.85),
            (0.75, 1.35, -0.8),
            (-0.75, 1.35, -0.8),
        ]
        for v in side_window_l_verts:
            self.add_vertex(*v)
        vs1 = self.vertex_index - 4
        vs2 = self.vertex_index - 3
        vs3 = self.vertex_index - 2
        vs4 = self.vertex_index - 1
        self.add_quad(vs1, vs2, vs3, vs4)
        
        # Side windows (right)
        side_window_r_verts = [
            (-0.8, 0.9, 0.85),
            (0.8, 0.9, 0.85),
            (0.75, 1.35, 0.8),
            (-0.75, 1.35, 0.8),
        ]
        for v in side_window_r_verts:
            self.add_vertex(*v)
        vs1 = self.vertex_index - 4
        vs2 = self.vertex_index - 3
        vs3 = self.vertex_index - 2
        vs4 = self.vertex_index - 1
        self.add_quad(vs1, vs2, vs3, vs4)
    
    def generate_obj(self, filename):
        """Generate the OBJ file"""
        print("Creating Chevrolet Impala 1967 model...")
        
        # Create main body
        length, width, wheelbase, ground_y = self.create_body()
        
        # Create wheels
        self.create_wheels_positions(length, width, wheelbase, ground_y)
        
        # Add details
        self.create_details()
        
        # Write OBJ file
        with open(filename, 'w') as f:
            # Header
            f.write("# Chevrolet Impala 1967 3D Model\n")
            f.write("# Generated for Blender\n")
            f.write(f"# Vertices: {len(self.vertices)}\n")
            f.write(f"# Faces: {len(self.faces)}\n")
            f.write("\n")
            
            # Write vertices
            f.write("# Vertices\n")
            for v in self.vertices:
                f.write(f"v {v[0]:.6f} {v[1]:.6f} {v[2]:.6f}\n")
            f.write("\n")
            
            # Write faces
            f.write("# Faces\n")
            for face in self.faces:
                if len(face) == 4:
                    f.write(f"f {face[0]} {face[1]} {face[2]} {face[3]}\n")
                elif len(face) == 3:
                    f.write(f"f {face[0]} {face[1]} {face[2]}\n")
        
        print(f"Model saved to: {filename}")
        print(f"Total vertices: {len(self.vertices)}")
        print(f"Total faces: {len(self.faces)}")
        
        return filename


def main():
    output_dir = "/workspace"
    output_file = os.path.join(output_dir, "chevrolet_impala_1967.obj")
    
    model = Impala1967Model()
    model.generate_obj(output_file)
    
    # Also create a simple MTL material file
    mtl_file = os.path.join(output_dir, "chevrolet_impala_1967.mtl")
    with open(mtl_file, 'w') as f:
        f.write("# Chevrolet Impala 1967 Materials\n")
        f.write("\n")
        f.write("newmtl BodyPaint\n")
        f.write("Ka 0.1 0.1 0.1\n")
        f.write("Kd 0.8 0.1 0.1\n")  # Red color
        f.write("Ks 0.5 0.5 0.5\n")
        f.write("Ns 50\n")
        f.write("\n")
        f.write("newmtl Chrome\n")
        f.write("Ka 0.3 0.3 0.3\n")
        f.write("Kd 0.9 0.9 0.9\n")
        f.write("Ks 0.9 0.9 0.9\n")
        f.write("Ns 100\n")
        f.write("\n")
        f.write("newmtl Glass\n")
        f.write("Ka 0.1 0.1 0.1\n")
        f.write("Kd 0.5 0.7 0.9\n")
        f.write("Ks 0.3 0.3 0.3\n")
        f.write("d 0.5\n")
        f.write("\n")
        f.write("newmtl Tire\n")
        f.write("Ka 0.05 0.05 0.05\n")
        f.write("Kd 0.1 0.1 0.1\n")
        f.write("Ks 0.2 0.2 0.2\n")
        f.write("Ns 10\n")
        f.write("\n")
        f.write("newmtl Interior\n")
        f.write("Ka 0.1 0.1 0.1\n")
        f.write("Kd 0.2 0.15 0.1\n")
        f.write("Ks 0.1 0.1 0.1\n")
        f.write("Ns 20\n")
    
    print(f"Material file saved to: {mtl_file}")
    print("\nImport instructions for Blender:")
    print("1. Open Blender")
    print("2. File > Import > Wavefront (.obj)")
    print(f"3. Select: {output_file}")
    print("4. The model will be imported with materials from the .mtl file")


if __name__ == "__main__":
    main()

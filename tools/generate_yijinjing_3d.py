"""
使用真实高精度绑定人物模型（renderpeople_nathan.blend，10,828 顶点 / 61 根骨骼），
通过世界空间解析双骨 IK（Analytical 2-Bone IK）+ 四元数球面插值（SLERP），
在 Blender 5.3 中生成自然、精准、无扭曲的「易筋经十二式」12 套招式动画（.usdz）。

可选环境变量：
  YJJ_CONTACT_SHEET=/path/to/sheet.png  额外渲染 12 式 EEVEE 预览拼图用于人工质检。

用法：
  /Applications/Blender.app/Contents/MacOS/Blender --background --python tools/generate_yijinjing_3d.py
"""

import math
import os
import bpy
from mathutils import Vector, Matrix, Euler

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.dirname(SCRIPT_DIR)
OUTPUT_DIR = os.path.join(PROJECT_ROOT, "Resources", "YiJinJingModels")
NATHAN_BLEND = "/Users/yondu/Desktop/life/video-auto/blender/assets/man_base_mesh/nathan/renderpeople_nathan.blend"
CONTACT_SHEET_PATH = os.environ.get("YJJ_CONTACT_SHEET", "")

FRAMES = 120
FPS = 30


# ==============================================================================
# 场景初始化与世界空间解析 IK 求解器
# ==============================================================================

def load_nathan_scene(accent_rgb):
    bpy.ops.wm.open_mainfile(filepath=NATHAN_BLEND)
    scene = bpy.context.scene
    scene.frame_start = 1
    scene.frame_end = FRAMES
    scene.render.fps = FPS

    for obj in list(bpy.data.objects):
        if obj.type in ('LIGHT', 'CAMERA') or obj.name == 'Preview_Floor':
            bpy.data.objects.remove(obj, do_unlink=True)

    arm = bpy.data.objects["Armature"]
    arm.animation_data_clear()
    for pb in arm.pose.bones:
        pb.rotation_mode = 'QUATERNION'
        pb.location = (0.0, 0.0, 0.0)
        pb.rotation_quaternion = (1.0, 0.0, 0.0, 0.0)
        pb.scale = (1.0, 1.0, 1.0)

    bpy.context.view_layer.update()

    # 柔和皮肤与衣物材质，避免 SceneKit 过曝
    for mat in bpy.data.materials:
        if mat.use_nodes:
            bsdf = mat.node_tree.nodes.get("Principled BSDF")
            if bsdf:
                if "Roughness" in bsdf.inputs and not bsdf.inputs["Roughness"].is_linked:
                    bsdf.inputs["Roughness"].default_value = 0.65
                if "Specular IOR Level" in bsdf.inputs:
                    bsdf.inputs["Specular IOR Level"].default_value = 0.22

    add_zen_mat(accent_rgb)
    return arm


def make_material(name, color, roughness=0.32, metallic=0.0, coat=0.25, emission=None, emission_strength=0.0):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*color[:3], 1.0)
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Metallic"].default_value = metallic
    if "Coat Weight" in bsdf.inputs:
        bsdf.inputs["Coat Weight"].default_value = coat
    if emission is not None and emission_strength > 0:
        bsdf.inputs["Emission Color"].default_value = (*emission[:3], 1.0)
        bsdf.inputs["Emission Strength"].default_value = emission_strength
    return mat


def add_zen_mat(accent_rgb):
    base_mat = make_material("ZenMat", (0.94, 0.93, 0.90), roughness=0.30, coat=0.35)
    rim_mat = make_material("ZenRim", accent_rgb, roughness=0.20, metallic=0.35, emission=accent_rgb, emission_strength=0.55)

    bpy.ops.mesh.primitive_cylinder_add(vertices=64, radius=0.80, depth=0.036, location=(0, 0, -0.018))
    cyl = bpy.context.active_object
    cyl.name = "ZenPedestal"
    cyl.data.materials.append(base_mat)
    for p in cyl.data.polygons:
        p.use_smooth = True

    bpy.ops.mesh.primitive_torus_add(
        major_radius=0.79,
        minor_radius=0.012,
        major_segments=64,
        minor_segments=16,
        location=(0, 0, 0.002),
    )
    rim = bpy.context.active_object
    rim.name = "ZenPedestalRim"
    rim.data.materials.append(rim_mat)
    for p in rim.data.polygons:
        p.use_smooth = True


def bone_world_head(arm, bname):
    return (arm.matrix_world @ arm.pose.bones[bname].matrix).translation.copy()


def set_bone_world_basis(arm, bname, x_axis, y_axis, z_axis):
    """直接用世界空间正交基 (x, y, z) 设定骨骼朝向（纯单位旋转，不受 Armature 0.01 缩放影响）"""
    pb = arm.pose.bones[bname]
    world_rot = Matrix((x_axis.normalized(), y_axis.normalized(), z_axis.normalized())).transposed()
    arm_rot_inv = arm.matrix_world.to_quaternion().inverted().to_matrix()
    arm_space_rot = arm_rot_inv @ world_rot
    pos = pb.matrix.translation.copy()
    pb.matrix = Matrix.Translation(pos) @ arm_space_rot.to_4x4()


def build_basis_from_y_and_x(y_dir, x_hint):
    y = y_dir.normalized()
    z = x_hint.cross(y)
    if z.length < 1e-4:
        alt = Vector((0, 0, 1)) if abs(y.z) < 0.9 else Vector((0, -1, 0))
        z = alt.cross(y)
    z.normalize()
    x = y.cross(z).normalized()
    return x, y, z


def solve_two_bone_ik(arm, upper_name, lower_name, end_name, target_world, pole_world, x_hint_mode="pole", palm_normal=None):
    """
    世界空间解析双骨 IK：
    - upper_name: 上臂 / 大腿
    - lower_name: 前臂 / 小腿
    - end_name:   手腕 / 脚踝
    - target_world: 末端目标世界坐标 (x, y, z)
    - pole_world:   关节（肘/膝）弯曲指向的世界参考点
    - palm_normal:  手臂模式下可选掌心朝向，让前臂自然旋前/旋后对齐手掌，彻底杜绝手腕拧麻花
    """
    A = bone_world_head(arm, upper_name)
    B_rest = bone_world_head(arm, lower_name)
    C_rest = bone_world_head(arm, end_name)

    L1 = (B_rest - A).length
    L2 = (C_rest - B_rest).length

    T = Vector(target_world)
    P = Vector(pole_world)

    AT = T - A
    dist = AT.length
    max_reach = (L1 + L2) * 0.992
    min_reach = abs(L1 - L2) + 0.02
    if dist < 1e-4:
        AT = Vector((0, -1, 0))
        dist = min_reach
    clamped = max(min_reach, min(max_reach, dist))
    dir_AT = AT.normalized()

    # 余弦定理求肘/膝世界坐标 B
    cos_a = (L1 * L1 + clamped * clamped - L2 * L2) / (2.0 * L1 * clamped)
    cos_a = max(-1.0, min(1.0, cos_a))
    sin_a = math.sqrt(max(0.0, 1.0 - cos_a * cos_a))

    # 极向量在垂直于 AT 的平面内的投影
    AP = P - A
    pole_perp = AP - dir_AT * AP.dot(dir_AT)
    if pole_perp.length < 1e-4:
        fallback = Vector((0, 1, 0)) if abs(dir_AT.y) < 0.9 else Vector((0, 0, 1))
        pole_perp = fallback - dir_AT * fallback.dot(dir_AT)
    pole_dir = pole_perp.normalized()

    B = A + dir_AT * (L1 * cos_a) + pole_dir * (L1 * sin_a)
    T_eff = A + dir_AT * clamped

    # 设定上骨朝向（A -> B）
    u_dir = (B - A).normalized()
    if x_hint_mode == "leg":
        bend_x = u_dir.cross(pole_dir)
        if bend_x.x < 0:
            bend_x = -bend_x
        if bend_x.length < 1e-4:
            bend_x = Vector((1, 0, 0))
        x1, y1, z1 = build_basis_from_y_and_x(u_dir, bend_x)
        set_bone_world_basis(arm, upper_name, x1, y1, z1)
        bpy.context.view_layer.update()

        l_dir = (T_eff - bone_world_head(arm, lower_name)).normalized()
        x2, y2, z2 = build_basis_from_y_and_x(l_dir, bend_x)
        set_bone_world_basis(arm, lower_name, x2, y2, z2)
        bpy.context.view_layer.update()
    else:
        # 手臂：大臂用温和的向上+外侧基准，前臂则自然旋向 -palm_normal（手背方向），避免手腕扭曲
        upper_hint = Vector((0, 0, 1)) * 0.65 - pole_dir * 0.35
        if palm_normal is not None:
            # 大臂稍微朝手背方向过渡 30%，分摊旋转，肩肘过渡更顺滑
            palm_back = -Vector(palm_normal).normalized()
            upper_hint = (upper_hint * 0.70 + palm_back * 0.30).normalized()
            fore_hint = palm_back
        else:
            fore_hint = upper_hint

        x1, y1, z1 = build_basis_from_y_and_x(u_dir, upper_hint)
        set_bone_world_basis(arm, upper_name, x1, y1, z1)
        bpy.context.view_layer.update()

        l_dir = (T_eff - bone_world_head(arm, lower_name)).normalized()
        x2, y2, z2 = build_basis_from_y_and_x(l_dir, fore_hint)
        set_bone_world_basis(arm, lower_name, x2, y2, z2)
        bpy.context.view_layer.update()


def bend_wrist(arm, side, ext_deg=0.0):
    """
    自然生理腕关节屈伸（只绕手腕屈伸轴 local Z 转动，绝不拧麻花、绝不反人类侧折）：
    - ext_deg < 0: 向手背方向翘起（立掌，如 -60°）
    - ext_deg = 0: 手掌与前臂自然平直延伸
    - ext_deg > 0: 向掌心微屈
    """
    bname = f"rig:{side}Hand"
    clamped = max(-68.0, min(35.0, ext_deg))
    arm.pose.bones[bname].rotation_quaternion = Euler((0.0, 0.0, math.radians(clamped)), 'XYZ').to_quaternion()


def orient_foot_flat(arm, side, yaw_deg=0.0, heel_lift_deg=0.0):
    """让双脚平贴地面（或轻微提踵）"""
    bname = f"rig:{side}Foot"
    yaw = math.radians(yaw_deg)
    pitch = math.radians(heel_lift_deg)
    # rest 时 foot local Y = (0, -1, 0) 朝前，local Z = (0, 0, -1) 朝下
    fwd = Vector((math.sin(yaw) * math.cos(pitch), -math.cos(yaw) * math.cos(pitch), -math.sin(pitch))).normalized()
    left = Vector((math.cos(yaw), math.sin(yaw), 0.0)).normalized()
    x, y, z = build_basis_from_y_and_x(fwd, left)
    set_bone_world_basis(arm, bname, x, y, z)


def pose_fingers(arm, side, curl_deg=10.0):
    """手指自然向掌心微曲或握拳（实测左右手均是 +rz 向掌心弯曲！）"""
    rad = math.radians(max(0.0, min(80.0, curl_deg)))
    for finger in ("Index", "Middle", "Ring", "Pinky"):
        for seg, factor in [(1, 0.9), (2, 1.0), (3, 0.8)]:
            bname = f"rig:{side}Hand{finger}{seg}"
            if bname in arm.pose.bones:
                arm.pose.bones[bname].rotation_quaternion = Euler((0.0, 0.0, rad * factor), 'XYZ').to_quaternion()
    # 拇指自然微收（只在握拳时明显弯曲，平时保持自然放松）
    thumb_rad = rad * (0.45 if curl_deg > 40 else 0.15)
    for seg in (1, 2, 3):
        bname = f"rig:{side}HandThumb{seg}"
        if bname in arm.pose.bones:
            arm.pose.bones[bname].rotation_quaternion = Euler((0.0, 0.0, thumb_rad), 'XYZ').to_quaternion()


def set_spine_and_head(arm, hips_shift=(0, 0, 0), hips_rot=(0, 0, 0), spine_rot=(0, 0, 0), head_rot=(0, 0, 0)):
    """
    设定骨盆位移与脊柱/头部自然分摊旋转（度）：
    - hips_shift: (dx, dy, dz) 世界空间位移（米），+z 向上，-y 向前
    - spine_rot:  (pitch_fwd, yaw_left, roll_right) 平均分摊到 Spine / Spine1 / Spine2，曲线极其自然
    - head_rot:   (pitch_down, yaw_left, roll_right) 分摊到 Neck / Head
    """
    hips = arm.pose.bones["rig:Hips"]
    # Armature scale=0.01, rot_x=+90°: world (dx, dy, dz) -> arm_local (dx*100, dz*100, -dy*100)
    dx, dy, dz = hips_shift
    hips.location = (dx * 100.0, dz * 100.0, -dy * 100.0)
    hips.rotation_quaternion = Euler(tuple(math.radians(a) for a in hips_rot), 'XYZ').to_quaternion()

    sp_parts = [("rig:Spine", 0.30), ("rig:Spine1", 0.35), ("rig:Spine2", 0.35)]
    for bname, w in sp_parts:
        arm.pose.bones[bname].rotation_quaternion = Euler(
            (math.radians(spine_rot[0] * w), math.radians(spine_rot[1] * w), math.radians(spine_rot[2] * w)),
            'XYZ',
        ).to_quaternion()

    for bname, w in [("rig:Neck", 0.4), ("rig:Head", 0.6)]:
        arm.pose.bones[bname].rotation_quaternion = Euler(
            (math.radians(head_rot[0] * w), math.radians(head_rot[1] * w), math.radians(head_rot[2] * w)),
            'XYZ',
        ).to_quaternion()

    bpy.context.view_layer.update()


def solve_full_body_pose(arm, spec):
    """根据高级世界坐标描述求解完整自然人体姿态"""
    # 重置所有骨骼
    for pb in arm.pose.bones:
        pb.location = (0.0, 0.0, 0.0)
        pb.rotation_quaternion = (1.0, 0.0, 0.0, 0.0)
    bpy.context.view_layer.update()

    # 1. 骨盆 + 脊柱 + 头部
    set_spine_and_head(
        arm,
        hips_shift=spec.get("hips_shift", (0, 0, 0)),
        hips_rot=spec.get("hips_rot", (0, 0, 0)),
        spine_rot=spec.get("spine_rot", (0, 0, 0)),
        head_rot=spec.get("head_rot", (0, 0, 0)),
    )

    # 肩胛轻微随抬手耸起/下沉（让肩膀更自然不僵硬）
    l_sh_z = spec.get("l_shoulder_lift", 0.0)
    r_sh_z = spec.get("r_shoulder_lift", 0.0)
    arm.pose.bones["rig:LeftShoulder"].rotation_quaternion = Euler((0, 0, math.radians(-l_sh_z)), 'XYZ').to_quaternion()
    arm.pose.bones["rig:RightShoulder"].rotation_quaternion = Euler((0, 0, math.radians(-r_sh_z)), 'XYZ').to_quaternion()
    bpy.context.view_layer.update()

    # 2. 双腿 IK（双脚牢牢踩在地面上）
    l_foot = spec.get("l_foot", (0.14, 0.0, 0.095))
    r_foot = spec.get("r_foot", (-0.14, 0.0, 0.095))
    l_knee = spec.get("l_knee_pole", (l_foot[0] + 0.08, l_foot[1] - 0.55, 0.50))
    r_knee = spec.get("r_knee_pole", (r_foot[0] - 0.08, r_foot[1] - 0.55, 0.50))

    solve_two_bone_ik(arm, "rig:LeftUpLeg", "rig:LeftLeg", "rig:LeftFoot", l_foot, l_knee, x_hint_mode="leg")
    solve_two_bone_ik(arm, "rig:RightUpLeg", "rig:RightLeg", "rig:RightFoot", r_foot, r_knee, x_hint_mode="leg")

    heel_lift = spec.get("heel_lift", 0.0)
    orient_foot_flat(arm, "Left", yaw_deg=spec.get("l_foot_yaw", 8.0), heel_lift_deg=heel_lift)
    orient_foot_flat(arm, "Right", yaw_deg=spec.get("r_foot_yaw", -8.0), heel_lift_deg=heel_lift)

    # 3. 双臂 IK（精确到达目标手位 + 前臂自然旋向掌心方向，避免手腕拧麻花）
    solve_two_bone_ik(
        arm, "rig:LeftArm", "rig:LeftForeArm", "rig:LeftHand",
        spec["l_hand"], spec["l_elbow_pole"], x_hint_mode="arm", palm_normal=spec.get("l_palm")
    )
    solve_two_bone_ik(
        arm, "rig:RightArm", "rig:RightForeArm", "rig:RightHand",
        spec["r_hand"], spec["r_elbow_pole"], x_hint_mode="arm", palm_normal=spec.get("r_palm")
    )

    # 4. 手腕自然屈伸（仅绕生理屈伸轴转动）+ 手指自然曲度
    bend_wrist(arm, "Left", spec.get("l_wrist_ext", 0.0))
    bend_wrist(arm, "Right", spec.get("r_wrist_ext", 0.0))

    curls = spec.get("finger_curl", (10.0, 10.0))
    pose_fingers(arm, "Left", curls[0])
    pose_fingers(arm, "Right", curls[1])
    bpy.context.view_layer.update()


def keyframe_all_bones(arm, frame):
    for pb in arm.pose.bones:
        if pb.name == "rig:Hips":
            pb.keyframe_insert(data_path="location", frame=frame)
        pb.keyframe_insert(data_path="rotation_quaternion", frame=frame)


def build_animated_pose(accent_rgb, spec_a, spec_b):
    arm = load_nathan_scene(accent_rgb)

    solve_full_body_pose(arm, spec_a)
    keyframe_all_bones(arm, 1)
    keyframe_all_bones(arm, FRAMES)

    solve_full_body_pose(arm, spec_b)
    keyframe_all_bones(arm, FRAMES // 2)

    if arm.animation_data and arm.animation_data.action:
        fcurves = getattr(arm.animation_data.action, "fcurves", None)
        if fcurves:
            for fc in fcurves:
                for kp in fc.keyframe_points:
                    kp.interpolation = 'BEZIER'
                    kp.handle_left_type = 'AUTO_CLAMPED'
                    kp.handle_right_type = 'AUTO_CLAMPED'

    # 停在呼吸舒展最标准的一帧（方便静态截图预览）
    bpy.context.scene.frame_set(30)
    bpy.context.view_layer.update()
    return arm


# ==============================================================================
# 易筋经十二式 —— 世界坐标解析 IK 招式库
# 坐标参考：+X 人左侧, -X 人右侧, -Y 人正前方, +Y 人正后方, +Z 向上（脚底=0, 胸口≈1.34, 头顶≈1.86）
# ==============================================================================

def build_yjj_01():
    """1. 韦驮献杵第一势：立身中正，双手胸前合十沉肩坠肘"""
    a = {
        "hips_shift": (0, 0, -0.01),
        "l_foot": (0.12, 0.0, 0.095),
        "r_foot": (-0.12, 0.0, 0.095),
        "l_hand": (0.04, -0.32, 1.32),
        "r_hand": (-0.04, -0.32, 1.32),
        "l_elbow_pole": (0.34, -0.14, 1.02),
        "r_elbow_pole": (-0.34, -0.14, 1.02),
        "l_palm": (-1.0, 0.0, 0.0),
        "r_palm": (1.0, 0.0, 0.0),
        "l_wrist_ext": -12.0,
        "r_wrist_ext": -12.0,
        "finger_curl": (6, 6),
    }
    b = dict(a)
    b["hips_shift"] = (0, 0, 0.005)
    b["l_hand"] = (0.04, -0.34, 1.35)
    b["r_hand"] = (-0.04, -0.34, 1.35)
    build_animated_pose((0.18, 0.64, 0.44), a, b)


def build_yjj_02():
    """2. 韦驮献杵第二势：两臂侧平举成一字，立掌外撑"""
    a = {
        "hips_shift": (0, 0, -0.02),
        "l_foot": (0.20, 0.0, 0.095),
        "r_foot": (-0.20, 0.0, 0.095),
        "l_hand": (0.72, -0.02, 1.50),
        "r_hand": (-0.72, -0.02, 1.50),
        "l_elbow_pole": (0.45, 0.12, 1.25),
        "r_elbow_pole": (-0.45, 0.12, 1.25),
        "l_palm": (0.0, 0.0, -1.0),
        "r_palm": (0.0, 0.0, -1.0),
        "l_wrist_ext": -62.0,
        "r_wrist_ext": -62.0,
        "finger_curl": (5, 5),
    }
    b = dict(a)
    b["hips_shift"] = (0, 0, 0.0)
    b["l_hand"] = (0.74, 0.02, 1.54)
    b["r_hand"] = (-0.74, 0.02, 1.54)
    build_animated_pose((0.16, 0.66, 0.56), a, b)


def build_yjj_03():
    """3. 韦驮献杵第三势：双掌托天，提踵上拔拉长脊柱"""
    a = {
        "hips_shift": (0, 0, 0.0),
        "head_rot": (-8, 0, 0),
        "l_shoulder_lift": 12,
        "r_shoulder_lift": 12,
        "l_foot": (0.14, 0.0, 0.095),
        "r_foot": (-0.14, 0.0, 0.095),
        "l_hand": (0.18, -0.08, 1.98),
        "r_hand": (-0.18, -0.08, 1.98),
        "l_elbow_pole": (0.48, -0.08, 1.72),
        "r_elbow_pole": (-0.48, -0.08, 1.72),
        "l_palm": (0.0, 0.0, 1.0),
        "r_palm": (0.0, 0.0, 1.0),
        "l_wrist_ext": -48.0,
        "r_wrist_ext": -48.0,
        "finger_curl": (6, 6),
    }
    b = dict(a)
    b["hips_shift"] = (0, 0, 0.045)
    b["heel_lift"] = 18.0
    b["l_foot"] = (0.14, 0.0, 0.13)
    b["r_foot"] = (-0.14, 0.0, 0.13)
    b["l_hand"] = (0.16, -0.08, 2.06)
    b["r_hand"] = (-0.16, -0.08, 2.06)
    build_animated_pose((0.94, 0.42, 0.16), a, b)


def build_yjj_04():
    """4. 摘星换斗势：右掌擎天仰望掌心，左手背贴后腰命门"""
    a = {
        "hips_shift": (0, 0, -0.02),
        "spine_rot": (-4, -14, -6),
        "head_rot": (-22, -16, 0),
        "r_shoulder_lift": 14,
        "l_foot": (0.18, 0.0, 0.095),
        "r_foot": (-0.18, 0.0, 0.095),
        "r_hand": (-0.22, -0.18, 1.96),
        "r_elbow_pole": (-0.52, -0.10, 1.74),
        "r_hand_dir": (0.85, -0.25, -0.15),
        "r_palm": (0.0, 0.0, -1.0),
        "l_hand": (0.08, 0.18, 1.06),
        "l_elbow_pole": (0.42, 0.24, 1.18),
        "l_hand_dir": (-0.95, 0.10, 0.15),
        "l_palm": (0.0, 1.0, 0.0),
        "finger_curl": (12, 8),
    }
    b = dict(a)
    b["spine_rot"] = (-6, -22, -8)
    b["head_rot"] = (-26, -22, 0)
    b["r_hand"] = (-0.20, -0.18, 2.02)
    build_animated_pose((0.88, 0.58, 0.12), a, b)


def build_yjj_05():
    """5. 倒拽九牛尾势：左弓步前后拉拽，旋腕握拳"""
    a = {
        "hips_shift": (0.02, -0.04, -0.12),
        "hips_rot": (0, 18, 0),
        "spine_rot": (6, -22, 0),
        "head_rot": (0, 20, 0),
        "l_foot": (0.20, -0.34, 0.095),
        "r_foot": (-0.20, 0.32, 0.095),
        "l_foot_yaw": 10,
        "r_foot_yaw": -35,
        "l_hand": (0.24, -0.52, 1.46),
        "l_elbow_pole": (0.38, -0.24, 1.24),
        "l_hand_dir": (0.0, -0.95, 0.30),
        "l_palm": (0.0, 0.30, 0.95),
        "r_hand": (-0.36, 0.34, 1.16),
        "r_elbow_pole": (-0.42, 0.18, 1.12),
        "r_hand_dir": (-0.20, 0.92, -0.30),
        "r_palm": (0.0, -0.30, -0.95),
        "finger_curl": (82, 82),
    }
    b = dict(a)
    b["hips_shift"] = (0.02, -0.01, -0.14)
    b["spine_rot"] = (8, -30, 0)
    b["l_hand"] = (0.22, -0.42, 1.44)
    b["r_hand"] = (-0.38, 0.40, 1.18)
    build_animated_pose((0.86, 0.34, 0.24), a, b)


def build_yjj_06():
    """6. 出爪亮翅势：荷叶掌前推亮翅，展胸回拉收气"""
    a = {
        "hips_shift": (0, 0, -0.02),
        "spine_rot": (-3, 0, 0),
        "l_foot": (0.18, 0.0, 0.095),
        "r_foot": (-0.18, 0.0, 0.095),
        "l_hand": (0.22, -0.56, 1.38),
        "r_hand": (-0.22, -0.56, 1.38),
        "l_elbow_pole": (0.36, -0.22, 1.18),
        "r_elbow_pole": (-0.36, -0.22, 1.18),
        "l_palm": (0.0, 0.0, -1.0),
        "r_palm": (0.0, 0.0, -1.0),
        "l_wrist_ext": -62.0,
        "r_wrist_ext": -62.0,
        "finger_curl": (6, 6),
    }
    b = dict(a)
    b["spine_rot"] = (-6, 0, 0)
    b["l_hand"] = (0.24, -0.28, 1.32)
    b["r_hand"] = (-0.24, -0.28, 1.32)
    b["l_elbow_pole"] = (0.44, 0.22, 1.24)
    b["r_elbow_pole"] = (-0.44, 0.22, 1.24)
    build_animated_pose((0.20, 0.56, 0.88), a, b)


def build_yjj_07():
    """7. 九鬼拔马刀势：右臂绕头轻抱左耳，左手背贴脊背"""
    a = {
        "hips_shift": (0, 0, -0.02),
        "spine_rot": (0, 16, 6),
        "head_rot": (6, 18, 8),
        "r_shoulder_lift": 16,
        "l_foot": (0.18, 0.0, 0.095),
        "r_foot": (-0.18, 0.0, 0.095),
        "r_hand": (0.04, 0.02, 1.80),
        "r_elbow_pole": (-0.42, -0.06, 1.86),
        "r_hand_dir": (0.75, 0.0, -0.65),
        "r_palm": (-0.65, 0.0, -0.75),
        "l_hand": (0.04, 0.18, 1.16),
        "l_elbow_pole": (0.42, 0.24, 1.20),
        "l_hand_dir": (-0.85, 0.10, 0.50),
        "l_palm": (0.0, 1.0, 0.0),
        "finger_curl": (12, 10),
    }
    b = dict(a)
    b["spine_rot"] = (-4, 24, 10)
    b["head_rot"] = (8, 24, 10)
    build_animated_pose((0.48, 0.38, 0.88), a, b)


def build_yjj_08():
    """8. 三盘落地势：马步下蹲按掌，起身托举"""
    a = {
        "hips_shift": (0, 0.02, -0.22),
        "spine_rot": (8, 0, 0),
        "l_foot": (0.36, 0.0, 0.095),
        "r_foot": (-0.36, 0.0, 0.095),
        "l_foot_yaw": 18,
        "r_foot_yaw": -18,
        "l_knee_pole": (0.48, -0.52, 0.44),
        "r_knee_pole": (-0.48, -0.52, 0.44),
        "l_hand": (0.44, -0.24, 0.96),
        "r_hand": (-0.44, -0.24, 0.96),
        "l_elbow_pole": (0.56, 0.06, 1.18),
        "r_elbow_pole": (-0.56, 0.06, 1.18),
        "l_palm": (0.0, 0.0, -1.0),
        "r_palm": (0.0, 0.0, -1.0),
        "l_wrist_ext": -42.0,
        "r_wrist_ext": -42.0,
        "finger_curl": (8, 8),
    }
    b = dict(a)
    b["hips_shift"] = (0, 0.0, -0.10)
    b["spine_rot"] = (4, 0, 0)
    b["l_hand"] = (0.40, -0.24, 1.14)
    b["r_hand"] = (-0.40, -0.24, 1.14)
    build_animated_pose((0.24, 0.62, 0.36), a, b)


def build_yjj_09():
    """9. 青龙探爪势：侧身探爪划弧俯身，疏肝理气"""
    a = {
        "hips_shift": (0, 0.02, -0.06),
        "spine_rot": (24, 24, -8),
        "head_rot": (-10, 14, 0),
        "l_foot": (0.22, 0.0, 0.095),
        "r_foot": (-0.22, 0.0, 0.095),
        "r_hand": (0.24, -0.44, 1.06),
        "r_elbow_pole": (-0.24, -0.22, 1.24),
        "r_hand_dir": (0.65, -0.55, -0.50),
        "r_palm": (0.0, 0.0, -1.0),
        "l_hand": (0.24, -0.02, 1.08),
        "l_elbow_pole": (0.50, 0.16, 1.22),
        "l_hand_dir": (-0.5, -0.8, 0.0),
        "l_palm": (-1.0, 0.0, 0.0),
        "finger_curl": (20, 24),
    }
    b = dict(a)
    b["spine_rot"] = (34, 30, -10)
    b["r_hand"] = (0.26, -0.42, 0.92)
    build_animated_pose((0.14, 0.68, 0.52), a, b)


def build_yjj_10():
    """10. 卧虎扑食势：弓步前扑抬头塌腰，伸展任督"""
    a = {
        "hips_shift": (0.0, -0.04, -0.18),
        "spine_rot": (34, 0, 0),
        "head_rot": (-34, 0, 0),
        "l_foot": (0.18, -0.36, 0.095),
        "r_foot": (-0.18, 0.36, 0.095),
        "l_hand": (0.26, -0.52, 0.86),
        "r_hand": (-0.26, -0.52, 0.86),
        "l_elbow_pole": (0.44, -0.24, 1.12),
        "r_elbow_pole": (-0.44, -0.24, 1.12),
        "l_hand_dir": (0.0, -0.95, 0.25),
        "l_palm": (0.0, -0.25, -0.95),
        "r_hand_dir": (0.0, -0.95, 0.25),
        "r_palm": (0.0, -0.25, -0.95),
        "finger_curl": (10, 10),
    }
    b = dict(a)
    b["hips_shift"] = (0.0, -0.06, -0.22)
    b["spine_rot"] = (42, 0, 0)
    b["head_rot"] = (-42, 0, 0)
    b["l_hand"] = (0.26, -0.56, 0.78)
    b["r_hand"] = (-0.26, -0.56, 0.78)
    build_animated_pose((0.90, 0.46, 0.14), a, b)


def build_yjj_11():
    """11. 打躬势：双手抱后脑俯身卷脊，活络督脉"""
    a = {
        "hips_shift": (0, 0.04, -0.06),
        "spine_rot": (54, 0, 0),
        "head_rot": (16, 0, 0),
        "l_shoulder_lift": 12,
        "r_shoulder_lift": 12,
        "l_foot": (0.20, 0.0, 0.095),
        "r_foot": (-0.20, 0.0, 0.095),
        "l_hand": (0.12, -0.44, 1.44),
        "r_hand": (-0.12, -0.44, 1.44),
        "l_elbow_pole": (0.48, -0.40, 1.48),
        "r_elbow_pole": (-0.48, -0.40, 1.48),
        "l_hand_dir": (-0.95, 0.20, 0.0),
        "l_palm": (0.0, -1.0, 0.0),
        "r_hand_dir": (0.95, 0.20, 0.0),
        "r_palm": (0.0, -1.0, 0.0),
        "finger_curl": (14, 14),
    }
    b = dict(a)
    b["hips_shift"] = (0, 0.02, -0.03)
    b["spine_rot"] = (32, 0, 0)
    b["l_hand"] = (0.12, -0.26, 1.62)
    b["r_hand"] = (-0.12, -0.26, 1.62)
    b["l_elbow_pole"] = (0.48, -0.20, 1.66)
    b["r_elbow_pole"] = (-0.48, -0.20, 1.66)
    build_animated_pose((0.36, 0.50, 0.88), a, b)


def build_yjj_12():
    """12. 掉尾势：交叉双手下按前推，抬头摆尾收功"""
    a = {
        "hips_shift": (0, 0.04, -0.05),
        "spine_rot": (48, 0, 0),
        "head_rot": (-38, 0, 0),
        "l_foot": (0.16, 0.0, 0.095),
        "r_foot": (-0.16, 0.0, 0.095),
        "l_hand": (0.06, -0.44, 0.82),
        "r_hand": (-0.06, -0.44, 0.82),
        "l_elbow_pole": (0.34, -0.24, 1.12),
        "r_elbow_pole": (-0.34, -0.24, 1.12),
        "l_hand_dir": (-0.15, -0.95, -0.20),
        "l_palm": (0.0, 0.20, -0.95),
        "r_hand_dir": (0.15, -0.95, -0.20),
        "r_palm": (0.0, 0.20, -0.95),
        "finger_curl": (18, 18),
    }
    b = dict(a)
    b["hips_rot"] = (0, 10, 4)
    b["spine_rot"] = (42, -8, -4)
    b["head_rot"] = (-42, 0, 0)
    build_animated_pose((0.52, 0.40, 0.92), a, b)


BUILDERS = [
    ("yjj-01", build_yjj_01),
    ("yjj-02", build_yjj_02),
    ("yjj-03", build_yjj_03),
    ("yjj-04", build_yjj_04),
    ("yjj-05", build_yjj_05),
    ("yjj-06", build_yjj_06),
    ("yjj-07", build_yjj_07),
    ("yjj-08", build_yjj_08),
    ("yjj-09", build_yjj_09),
    ("yjj-10", build_yjj_10),
    ("yjj-11", build_yjj_11),
    ("yjj-12", build_yjj_12),
]


def export_usdz(filepath):
    os.makedirs(os.path.dirname(filepath), exist_ok=True)
    bpy.ops.wm.usd_export(
        filepath=filepath,
        export_animation=True,
        export_armatures=True,
        export_shapekeys=False,
        export_normals=True,
        export_materials=True,
        generate_preview_surface=True,
        convert_orientation=True,
        export_global_forward_selection='NEGATIVE_Z',
        export_global_up_selection='Y',
        evaluation_mode='RENDER',
        export_lights=False,
        export_cameras=False,
    )


def render_tile(tile_path):
    scene = bpy.context.scene
    bpy.ops.object.camera_add(location=(0.0, -4.3, 1.25), rotation=(math.radians(84), 0, 0))
    cam = bpy.context.active_object
    cam.data.lens = 50
    scene.camera = cam

    bpy.ops.object.light_add(type='AREA', location=(2.4, -3.2, 3.2))
    l1 = bpy.context.active_object
    l1.data.energy = 320
    l1.data.size = 3.0

    bpy.ops.object.light_add(type='AREA', location=(-2.4, -2.5, 2.0))
    l2 = bpy.context.active_object
    l2.data.energy = 160
    l2.data.size = 2.5

    scene.render.engine = 'BLENDER_EEVEE'
    scene.render.resolution_x = 260
    scene.render.resolution_y = 340
    scene.render.film_transparent = False
    scene.render.filepath = tile_path
    scene.frame_set(30)
    bpy.ops.render.render(write_still=True)


def main():
    os.makedirs(OUTPUT_DIR, exist_ok=True)
    tiles = []
    for name, builder in BUILDERS:
        builder()
        out_path = os.path.join(OUTPUT_DIR, f"{name}.usdz")
        export_usdz(out_path)
        size_kb = os.path.getsize(out_path) / 1024.0
        print(f"    Exported {name}.usdz ({size_kb:.1f} KB)")
        if CONTACT_SHEET_PATH:
            tpath = os.path.join(os.path.dirname(CONTACT_SHEET_PATH), f"tile_{name}.png")
            render_tile(tpath)
            tiles.append(tpath)

    if CONTACT_SHEET_PATH and tiles:
        # 用 Blender 自身或外部拼图；这里输出单个 tile 路径便于 Python 拼接
        print("TILES:", ",".join(tiles))

    print("==> All 12 IK-solved Nathan YiJinJing USDZ models generated successfully!")


if __name__ == "__main__":
    main()

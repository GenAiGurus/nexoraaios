# NEXORA Phase 5 - Implementation Todo

## Step 1: Enhanced NEXORA Logo
- [x] Convert `lib/widgets/nexora_logo.dart` to StatefulWidget with derived 60fps animations
- [ ] Responsive size helper (phone 120-170, tablet 180-240, desktop 250-320, large 350+)
- [ ] Breathing/pulse scale animation
- [ ] Energy ripple rings
- [ ] Rotating light rays
- [ ] Magnetic hover attraction
- [ ] Keep triple glow + text/tagline support

## Step 2: Responsive Mascot Sizing
- [ ] Update `nova_bot_widget.dart` `_getResponsiveSize` to spec tiers
- [ ] Update `pinky_bot_widget.dart` `_getResponsiveSize` to spec tiers

## Step 3: Screen-Aware Mascot Guide
- [ ] Create new `lib/widgets/mascots/mascot_guide.dart`
- [ ] Watch `activeNavSectionProvider` + data streams
- [ ] Trigger contextual guidance via mascot controllers

## Step 4: Home Dashboard Firebase Data
- [ ] Replace hardcoded preview items with Firebase stream data
- [ ] Add premium empty states

## Step 5: NexoraBrandHeader adoption
- [ ] Adopt enhanced logo in `lib/widgets/universe/nexora_brand_header.dart`

## Step 6: Validation
- [ ] Run `flutter analyze`
- [ ] Fix every compile warning/error

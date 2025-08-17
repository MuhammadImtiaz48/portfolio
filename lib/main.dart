
        import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:async';
import 'dart:ui';
import 'package:get/get.dart';

void main() {
  runApp(const PortfolioApp());
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Professional Portfolio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF6C63FF),
        scaffoldBackgroundColor: const Color(0xFF0A0E27),
        fontFamily: 'SF Pro Display',
      ),
      home: const PortfolioHomePage(),
    );
  }
}

class PortfolioController extends GetxController 
    with GetTickerProviderStateMixin {
  final ScrollController scrollController = ScrollController();
  late AnimationController heroAnimationController;
  late AnimationController floatingAnimationController;
  late AnimationController pulseAnimationController;
  late AnimationController textAnimationController;
  late AnimationController particleAnimationController;
  
  late Animation<double> heroFadeAnimation;
  late Animation<Offset> heroSlideAnimation;
  late Animation<double> floatingAnimation;
  late Animation<double> pulseAnimation;
  late Animation<double> scaleAnimation;
  late Animation<double> rotationAnimation;
  
  final RxDouble scrollOffset = 0.0.obs;
  final RxInt selectedNavIndex = 0.obs;
  final RxBool isMenuOpen = false.obs;
  
  final GlobalKey aboutKey = GlobalKey();
  final GlobalKey skillsKey = GlobalKey();
  final GlobalKey projectsKey = GlobalKey();
  final GlobalKey experienceKey = GlobalKey();
  final GlobalKey contactKey = GlobalKey();

  final List<String> navItems = [
    'Home',
    'About',
    'Skills',
    'Projects',
    'Experience',
    'Contact'
  ];

  final RxList<Particle> particles = <Particle>[].obs;
  Timer? particleTimer;

  @override
  void onInit() {
    super.onInit();
    
    scrollController.addListener(() {
      scrollOffset.value = scrollController.offset;
    });

    heroAnimationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    floatingAnimationController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    pulseAnimationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    textAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    particleAnimationController = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..repeat();

    heroFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: heroAnimationController,
      curve: Curves.easeInOut,
    ));

    heroSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: heroAnimationController,
      curve: Curves.easeOutCubic,
    ));

    floatingAnimation = Tween<double>(
      begin: -10.0,
      end: 10.0,
    ).animate(CurvedAnimation(
      parent: floatingAnimationController,
      curve: Curves.easeInOut,
    ));

    pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: pulseAnimationController,
      curve: Curves.easeInOut,
    ));

    scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: heroAnimationController,
      curve: Curves.elasticOut,
    ));

    rotationAnimation = Tween<double>(
      begin: 0,
      end: 2 * math.pi,
    ).animate(particleAnimationController);

    heroAnimationController.forward();
    textAnimationController.forward();
    initializeParticles();
  }

  void initializeParticles() {
    particleTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (particles.length < 50) {
        particles.add(Particle());
      }
    });
  }

  void scrollToSection(GlobalKey key) {
    final context = key.currentContext;
    if (context != null) {
      final box = context.findRenderObject() as RenderBox?;
      if (box != null) {
        final position = box.localToGlobal(Offset.zero).dy + scrollController.offset - 100;
        scrollController.animateTo(
          position,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOutCubic,
        );
      }
    }
  }

  void toggleMenu() {
    isMenuOpen.toggle();
  }

  void selectNavItem(int index) {
    selectedNavIndex.value = index;
    isMenuOpen.value = false;
    
    switch(index) {
      case 1: scrollToSection(aboutKey); break;
      case 2: scrollToSection(skillsKey); break;
      case 3: scrollToSection(projectsKey); break;
      case 4: scrollToSection(experienceKey); break;
      case 5: scrollToSection(contactKey); break;
    }
  }

  @override
  void onClose() {
    scrollController.dispose();
    heroAnimationController.dispose();
    floatingAnimationController.dispose();
    pulseAnimationController.dispose();
    textAnimationController.dispose();
    particleAnimationController.dispose();
    particleTimer?.cancel();
    super.onClose();
  }
}

class PortfolioHomePage extends StatelessWidget {
  const PortfolioHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(PortfolioController());
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1200;

    return Scaffold(
      body: Stack(
        children: [
          // Animated Background - now properly observing particles
          GetBuilder<PortfolioController>(
            builder: (controller) {
              return AnimatedBackground(
                scrollOffset: controller.scrollOffset.value,
                particles: controller.particles,
                rotationAnimation: controller.rotationAnimation,
              );
            },
          ),
          
          CustomScrollView(
            controller: controller.scrollController,
            slivers: [
              SliverAppBar(
                expandedHeight: isMobile ? 80 : 100,
                floating: true,
                pinned: true,
                backgroundColor: const Color(0xFF0A0E27).withOpacity(0.9),
                flexibleSpace: FlexibleSpaceBar(
                  title: GetBuilder<PortfolioController>(
                    builder: (controller) {
                      return AnimatedOpacity(
                        opacity: controller.scrollOffset.value > 100 ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 300),
                        child: Text(
                          'Muhammad Imtiaz',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: isMobile ? 16 : 20,
                          ),
                        ),
                      );
                    },
                  ),
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFF6C63FF).withOpacity(0.3),
                          const Color(0xFF0A0E27),
                        ],
                      ),
                    ),
                    child: ClipRRect(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          color: Colors.transparent,
                        ),
                      ),
                    ),
                  ),
                ),
                actions: [
                  if (!isMobile)
                    ...List.generate(controller.navItems.length, (index) {
                      return GetBuilder<PortfolioController>(
                        builder: (controller) {
                          final isSelected = controller.selectedNavIndex.value == index;
                          return TextButton(
                            onPressed: () => controller.selectNavItem(index),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              padding: EdgeInsets.symmetric(
                                horizontal: isTablet ? 12 : 20,
                                vertical: isTablet ? 8 : 10,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(25),
                                color: isSelected
                                    ? const Color(0xFF6C63FF).withOpacity(0.2)
                                    : Colors.transparent,
                              ),
                              child: Text(
                                controller.navItems[index],
                                style: TextStyle(
                                  color: isSelected
                                      ? const Color(0xFF6C63FF)
                                      : Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: isTablet ? 12 : 14,
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    }),
                  
                  if (isMobile)
                    GetBuilder<PortfolioController>(
                      builder: (controller) {
                        return IconButton(
                          icon: AnimatedIcon(
                            icon: AnimatedIcons.menu_close,
                            progress: controller.isMenuOpen.value
                                ? const AlwaysStoppedAnimation(1.0)
                                : const AlwaysStoppedAnimation(0.0),
                          ),
                          onPressed: controller.toggleMenu,
                        );
                      },
                    ),
                ],
              ),
              
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    HeroSection(
                      heroFadeAnimation: controller.heroFadeAnimation,
                      heroSlideAnimation: controller.heroSlideAnimation,
                      floatingAnimation: controller.floatingAnimation,
                      pulseAnimation: controller.pulseAnimation,
                      scaleAnimation: controller.scaleAnimation,
                    ),
                    
                    AboutSection(key: controller.aboutKey),
                    SkillsSection(key: controller.skillsKey),
                    ProjectsSection(key: controller.projectsKey),
                    ExperienceSection(key: controller.experienceKey),
                    ContactSection(key: controller.contactKey),
                  ],
                ),
              ),
            ],
          ),
          
          // Mobile Menu
          GetBuilder<PortfolioController>(
            builder: (controller) {
              if (controller.isMenuOpen.value && isMobile) {
                return MobileMenuOverlay(
                  navItems: controller.navItems,
                  selectedIndex: controller.selectedNavIndex.value,
                  onItemSelected: controller.selectNavItem,
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }
}

// Particle class for background animation
class Particle {
  late double x;
  late double y;
  late double speed;
  late double size;
  late Color color;

  Particle() {
    final random = math.Random();
    x = random.nextDouble();
    y = random.nextDouble();
    speed = random.nextDouble() * 0.5 + 0.1;
    size = random.nextDouble() * 3 + 1;
    color = Colors.primaries[random.nextInt(Colors.primaries.length)]
        .withOpacity(random.nextDouble() * 0.5 + 0.2);
  }

  void update() {
    y -= speed * 0.01;
    if (y < 0) {
      y = 1.0;
      x = math.Random().nextDouble();
    }
  }
}

// Animated Background Widget
class AnimatedBackground extends StatelessWidget {
  final double scrollOffset;
  final List<Particle> particles;
  final Animation<double> rotationAnimation;

  const AnimatedBackground({
    super.key,
    required this.scrollOffset,
    required this.particles,
    required this.rotationAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: rotationAnimation,
      builder: (context, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: BackgroundPainter(
            scrollOffset: scrollOffset,
            particles: particles,
            rotation: rotationAnimation.value,
          ),
        );
      },
    );
  }
}

// Background Painter
class BackgroundPainter extends CustomPainter {
  final double scrollOffset;
  final List<Particle> particles;
  final double rotation;

  BackgroundPainter({
    required this.scrollOffset,
    required this.particles,
    required this.rotation,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    
    // Draw gradient background
    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        const Color(0xFF0A0E27),
        const Color(0xFF151A3C),
        const Color(0xFF1E2451),
      ],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    
    paint.shader = gradient;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
    
    // Draw animated particles
    for (final particle in particles) {
      particle.update();
      paint.shader = null;
      paint.color = particle.color;
      canvas.drawCircle(
        Offset(particle.x * size.width, particle.y * size.height),
        particle.size,
        paint,
      );
    }
    
    // Draw animated geometric shapes
    paint.color = const Color(0xFF6C63FF).withOpacity(0.05);
    paint.style = PaintingStyle.fill;
    
    canvas.save();
    canvas.translate(size.width * 0.8, size.height * 0.2);
    canvas.rotate(rotation);
    canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: 200, height: 200), paint);
    canvas.restore();
    
    canvas.save();
    canvas.translate(size.width * 0.2, size.height * 0.7);
    canvas.rotate(-rotation * 0.5);
    final path = Path();
    for (int i = 0; i < 6; i++) {
      final angle = (i * 60) * math.pi / 180;
      final x = 100 * math.cos(angle);
      final y = 100 * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(BackgroundPainter oldDelegate) => true;
}

// Hero Section
class HeroSection extends StatelessWidget {
  final Animation<double> heroFadeAnimation;
  final Animation<Offset> heroSlideAnimation;
  final Animation<double> floatingAnimation;
  final Animation<double> pulseAnimation;
  final Animation<double> scaleAnimation;

  const HeroSection({
    super.key,
    required this.heroFadeAnimation,
    required this.heroSlideAnimation,
    required this.floatingAnimation,
    required this.pulseAnimation,
    required this.scaleAnimation,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1200;

    return SizedBox(
      height: screenHeight,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 20 : 40,
          vertical: isMobile ? 40 : 0,
        ),
        child: Center(
          child: isMobile
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Mobile content
                    FadeTransition(
                      opacity: heroFadeAnimation,
                      child: SlideTransition(
                        position: heroSlideAnimation,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: 1),
                              duration: const Duration(seconds: 2),
                              builder: (context, value, child) {
                                return ShaderMask(
                                  shaderCallback: (bounds) {
                                    return LinearGradient(
                                      colors: [
                                        const Color(0xFF6C63FF),
                                        const Color(0xFFFF6584),
                                        const Color(0xFF6C63FF),
                                      ],
                                      stops: [0.0, value, 1.0],
                                    ).createShader(bounds);
                                  },
                                  child: const Text(
                                    'Hello, I\'m',
                                    style: TextStyle(
                                      fontSize: 24,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w300,
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 10),
                            AnimatedTextKit(
                              text: 'Muhammad Imtiaz',
                              textStyle: TextStyle(
                                fontSize: isMobile ? 40 : 70,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 10),
                            TypewriterAnimatedText(
                              text: 'Full Stack Developer & UI/UX Designer',
                              textStyle: TextStyle(
                                fontSize: isMobile ? 18 : 24,
                                color: const Color(0xFF6C63FF),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'I create beautiful, functional, and user-centered digital experiences with cutting-edge technologies.',
                              style: TextStyle(
                                fontSize: isMobile ? 14 : 16,
                                color: Colors.white70,
                                height: 1.6,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 40),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ScaleTransition(
                                  scale: pulseAnimation,
                                  child: GlowingButton(
                                    text: 'View My Work',
                                    onPressed: () {},
                                    color: const Color(0xFF6C63FF),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                OutlinedButton(
                                  onPressed: () {},
                                  style: OutlinedButton.styleFrom(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: isMobile ? 20 : 30,
                                      vertical: isMobile ? 12 : 18,
                                    ),
                                    side: const BorderSide(color: Color(0xFF6C63FF), width: 2),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                  ),
                                  child: Text(
                                    'Download CV',
                                    style: TextStyle(
                                      color: const Color(0xFF6C63FF),
                                      fontSize: isMobile ? 14 : 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Left Content
                    Expanded(
                      child: FadeTransition(
                        opacity: heroFadeAnimation,
                        child: SlideTransition(
                          position: heroSlideAnimation,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0, end: 1),
                                duration: const Duration(seconds: 2),
                                builder: (context, value, child) {
                                  return ShaderMask(
                                    shaderCallback: (bounds) {
                                      return LinearGradient(
                                        colors: [
                                          const Color(0xFF6C63FF),
                                          const Color(0xFFFF6584),
                                          const Color(0xFF6C63FF),
                                        ],
                                        stops: [0.0, value, 1.0],
                                      ).createShader(bounds);
                                    },
                                    child: const Text(
                                      'Hello, I\'m',
                                      style: TextStyle(
                                        fontSize: 30,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w300,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 10),
                              AnimatedTextKit(
                                text: 'Muhammad Imtiaz',
                                textStyle: TextStyle(
                                  fontSize: isTablet ? 50 : 70,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 10),
                              TypewriterAnimatedText(
                                text: 'Full Stack Developer & UI/UX Designer',
                                textStyle: TextStyle(
                                  fontSize: isTablet ? 20 : 24,
                                  color: const Color(0xFF6C63FF),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'I create beautiful, functional, and user-centered\ndigital experiences with cutting-edge technologies.',
                                style: TextStyle(
                                  fontSize: isTablet ? 14 : 16,
                                  color: Colors.white70,
                                  height: 1.6,
                                ),
                              ),
                              const SizedBox(height: 40),
                              Row(
                                children: [
                                  ScaleTransition(
                                    scale: pulseAnimation,
                                    child: GlowingButton(
                                      text: 'View My Work',
                                      onPressed: () {},
                                      color: const Color(0xFF6C63FF),
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  OutlinedButton(
                                    onPressed: () {},
                                    style: OutlinedButton.styleFrom(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: isTablet ? 20 : 30,
                                        vertical: isTablet ? 12 : 18,
                                      ),
                                      side: const BorderSide(color: Color(0xFF6C63FF), width: 2),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                    ),
                                    child: Text(
                                      'Download CV',
                                      style: TextStyle(
                                        color: const Color(0xFF6C63FF),
                                        fontSize: isTablet ? 14 : 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    
                    // Right Content - 3D Avatar/Image
                    if (!isMobile)
                      Expanded(
                        child: AnimatedBuilder(
                          animation: floatingAnimation,
                          builder: (context, child) {
                            return Transform.translate(
                              offset: Offset(0, floatingAnimation.value),
                              child: ScaleTransition(
                                scale: scaleAnimation,
                                child: Container(
                                  width: isTablet ? 300 : 400,
                                  height: isTablet ? 300 : 400,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color(0xFF6C63FF),
                                        Color(0xFFFF6584),
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF6C63FF).withOpacity(0.5),
                                        blurRadius: 50,
                                        spreadRadius: 10,
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Container(
                                      width: isTablet ? 280 : 380,
                                      height: isTablet ? 280 : 380,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Color(0xFF0A0E27),
                                      ),
                                      child: Icon(
                                        Icons.code,
                                        size: isTablet ? 120 : 150,
                                        color: const Color(0xFF6C63FF),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

// About Section
class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PortfolioController>();
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1200;

    return Obx(() => Container(
      padding: EdgeInsets.symmetric(
        vertical: isMobile ? 60 : 100,
        horizontal: isMobile ? 20 : 40,
      ),
      child: Column(
        children: [
          SectionTitle(title: 'About Me'),
          SizedBox(height: isMobile ? 30 : 50),
          isMobile
              ? Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 800),
                      transform: Matrix4.translationValues(
                        controller.scrollOffset.value > 300 ? 0 : -100,
                        0,
                        0,
                      ),
                      child: Container(
                        height: 300,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6C63FF), Color(0xFFFF6584)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF6C63FF).withOpacity(0.3),
                              blurRadius: 30,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.person,
                            size: 120,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 800),
                      transform: Matrix4.translationValues(
                        controller.scrollOffset.value > 300 ? 0 : 100,
                        0,
                        0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'Passionate Developer & Creative Thinker',
                            style: TextStyle(
                              fontSize: isMobile ? 24 : 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'With over 1 years of experience in software development, I specialize in creating robust, scalable applications that deliver exceptional user experiences. My journey began with a fascination for technology and has evolved into a career dedicated to pushing the boundaries of what\'s possible in digital innovation.',
                            style: TextStyle(
                              fontSize: isMobile ? 14 : 16,
                              color: Colors.white70,
                              height: 1.8,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'I believe in writing clean, maintainable code and following best practices. My approach combines technical expertise with creative problem-solving to deliver solutions that not only work but delight users.',
                            style: TextStyle(
                              fontSize: isMobile ? 14 : 16,
                              color: Colors.white70,
                              height: 1.8,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 30),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            alignment: WrapAlignment.center,
                            children: [
                              'Flutter',
                              'Dart',
                              'Python',
                              'Firebase',
                              'MongoDB',
                              'AWS',
                              'Docker',
                            ].map((skill) => AnimatedChip(label: skill)).toList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!isMobile)
                      Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 800),
                          transform: Matrix4.translationValues(
                            controller.scrollOffset.value > 300 ? 0 : -100,
                            0,
                            0,
                          ),
                          child: Container(
                            height: isTablet ? 350 : 400,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              gradient: const LinearGradient(
                                colors: [Color(0xFF6C63FF), Color(0xFFFF6584)],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF6C63FF).withOpacity(0.3),
                                  blurRadius: 30,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.person,
                                size: 150,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (!isMobile) SizedBox(width: isTablet ? 30 : 60),
                    Expanded(
                      flex: isTablet ? 3 : 2,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 800),
                        transform: Matrix4.translationValues(
                          controller.scrollOffset.value > 300 ? 0 : 100,
                          0,
                          0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Passionate Developer & Creative Thinker',
                              style: TextStyle(
                                fontSize: isTablet ? 28 : 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'With over 1 years of experience in software development, I specialize in creating robust, scalable applications that deliver exceptional user experiences. My journey began with a fascination for technology and has evolved into a career dedicated to pushing the boundaries of what\'s possible in digital innovation.',
                              style: TextStyle(
                                fontSize: isTablet ? 14 : 16,
                                color: Colors.white70,
                                height: 1.8,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'I believe in writing clean, maintainable code and following best practices. My approach combines technical expertise with creative problem-solving to deliver solutions that not only work but delight users.',
                              style: TextStyle(
                                fontSize: isTablet ? 14 : 16,
                                color: Colors.white70,
                                height: 1.8,
                              ),
                            ),
                            const SizedBox(height: 30),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                'Flutter',
                                'Dart',
                                'Python',
                                'Firebase',
                                'MongoDB',
                                'AWS',
                                'Docker',
                              ].map((skill) => AnimatedChip(label: skill)).toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        ],
      ),
    ));
  }
}

// Skills Section
class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PortfolioController>();
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1200;

    final skills = [
      {'name': 'Flutter', 'level': 0.95, 'color': Colors.blue},
      {'name': 'Dart', 'level': 0.92, 'color': Colors.cyan},
      {'name': 'Python', 'level': 0.85, 'color': Colors.green},
      {'name': 'Firebase', 'level': 0.90, 'color': Colors.orange},
      {'name': 'UI/UX Design', 'level': 0.88, 'color': Colors.purple},
    ];

    return Obx(() => Container(
      padding: EdgeInsets.symmetric(
        vertical: isMobile ? 60 : 100,
        horizontal: isMobile ? 20 : 40,
      ),
      child: Column(
        children: [
          SectionTitle(title: 'Technical Skills'),
          SizedBox(height: isMobile ? 30 : 50),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isMobile
                  ? 1
                  : isTablet
                      ? 2
                      : skills.length > 3 ? 3 : skills.length,
              childAspectRatio: isMobile ? 1.8 : 1.5,
              crossAxisSpacing: isMobile ? 15 : 30,
              mainAxisSpacing: isMobile ? 15 : 30,
            ),
            itemCount: skills.length,
            itemBuilder: (context, index) {
              final skill = skills[index];
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: controller.scrollOffset.value > 800 ? 1 : 0),
                duration: Duration(milliseconds: 800 + (index * 100)),
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: SkillCard(
                      name: skill['name'] as String,
                      level: skill['level'] as double,
                      color: skill['color'] as Color,
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    ));
  }
}

// Projects Section
class ProjectsSection extends StatefulWidget {
  const ProjectsSection({super.key});

  @override
  _ProjectsSectionState createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends State<ProjectsSection> {
  int _hoveredIndex = -1;
  final controller = Get.find<PortfolioController>();

  final List<Map<String, dynamic>> projects = [
    {
      'title': 'HealthTrack Pro',
      'description': 'A comprehensive health monitoring mobile app with real-time data sync.',
      'tech': ['Flutter', 'Firebase', 'Charts'],
      'color': const Color(0xFF00BCD4),
      'icon': Icons.health_and_safety,
    },
    {
      'title': 'E-Commerce Platform',
      'description': 'Full-featured online shopping platform with payment integration.',
      'tech': ['Flutter Web', 'Stripe', 'Node.js'],
      'color': const Color(0xFFFF5722),
      'icon': Icons.shopping_cart,
    },
    {
      'title': 'Social Connect',
      'description': 'Social media app with real-time messaging and stories feature.',
      'tech': ['Flutter', 'WebRTC', 'Socket.io'],
      'color': const Color(0xFF9C27B0),
      'icon': Icons.people,
    },
    {
      'title': 'Task Manager',
      'description': 'Project management tool with team collaboration features.',
      'tech': ['Flutter', 'GraphQL', 'PostgreSQL'],
      'color': const Color(0xFF4CAF50),
      'icon': Icons.task_alt,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1200;

    return Obx(() => Container(
      padding: EdgeInsets.symmetric(
        vertical: isMobile ? 60 : 100,
        horizontal: isMobile ? 20 : 40,
      ),
      child: Column(
        children: [
          SectionTitle(title: 'Featured Projects'),
          SizedBox(height: isMobile ? 30 : 50),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isMobile ? 1 : isTablet ? 2 : 3,
              childAspectRatio: isMobile ? 1.5 : 1.2,
              crossAxisSpacing: isMobile ? 15 : 30,
              mainAxisSpacing: isMobile ? 15 : 30,
            ),
            itemCount: projects.length,
            itemBuilder: (context, index) {
              return MouseRegion(
                onEnter: (_) => setState(() => _hoveredIndex = index),
                onExit: (_) => setState(() => _hoveredIndex = -1),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(
                    begin: 0,
                    end: controller.scrollOffset.value > 1200 ? 1 : 0,
                  ),
                  duration: Duration(milliseconds: 600 + (index * 100)),
                  builder: (context, value, child) {
                    return Transform(
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateY(_hoveredIndex == index ? 0.05 : 0)
                        ..scale(value),
                      alignment: Alignment.center,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        transform: Matrix4.identity()
                          ..translate(
                            0.0,
                            _hoveredIndex == index ? -10.0 : 0.0,
                          ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              projects[index]['color'] as Color,
                              (projects[index]['color'] as Color).withOpacity(0.7),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (projects[index]['color'] as Color).withOpacity(
                                _hoveredIndex == index ? 0.6 : 0.3,
                              ),
                              blurRadius: _hoveredIndex == index ? 30 : 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: ProjectCard(
                          project: projects[index],
                          isHovered: _hoveredIndex == index,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    ));
  }
}

// Experience Section
class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PortfolioController>();
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1200;

    final experiences = [
      {
        'title': 'Senior Flutter Developer',
        'company': 'Tech Innovations Inc.',
        'period': '2022 - Present',
        'description': 'Leading mobile development team, architecting scalable Flutter applications.',
      },
      {
        'title': 'Full Stack Developer',
        'company': 'Digital Solutions Ltd.',
        'period': '2020 - 2022',
        'description': 'Developed and maintained multiple web applications using React and Node.js.',
      },
      {
        'title': 'Mobile App Developer',
        'company': 'StartUp Hub',
        'period': '2019 - 2020',
        'description': 'Built native Android and iOS applications, transitioning to Flutter.',
      },
    ];

    return Obx(() => Container(
      padding: EdgeInsets.symmetric(
        vertical: isMobile ? 60 : 100,
        horizontal: isMobile ? 20 : 40,
      ),
      child: Column(
        children: [
          SectionTitle(title: 'Professional Experience'),
          SizedBox(height: isMobile ? 30 : 50),
          ...experiences.asMap().entries.map((entry) {
            final index = entry.key;
            final exp = entry.value;
            final isLeft = index % 2 == 0;
            
            return TweenAnimationBuilder<double>(
              tween: Tween(
                begin: 0,
                end: controller.scrollOffset.value > 1800 + (index * 100) ? 1 : 0,
              ),
              duration: const Duration(milliseconds: 800),
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(
                      isLeft && !isMobile ? -50 * (1 - value) : isMobile ? 0 : 50 * (1 - value),
                      0,
                    ),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 40),
                      child: isMobile
                          ? Column(
                              children: [
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: const Color(0xFF1E2451),
                                    border: Border.all(
                                      color: const Color(0xFF6C63FF).withOpacity(0.3),
                                      width: 2,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        exp['title']!,
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF6C63FF),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        exp['company']!,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        exp['period']!,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Colors.white54,
                                        ),
                                      ),
                                      const SizedBox(height: 15),
                                      Text(
                                        exp['description']!,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Colors.white70,
                                          height: 1.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          : Row(
                              mainAxisAlignment: isLeft
                                  ? MainAxisAlignment.start
                                  : MainAxisAlignment.end,
                              children: [
                                Container(
                                  width: isTablet
                                      ? screenWidth * 0.6
                                      : screenWidth * 0.4,
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: const Color(0xFF1E2451),
                                    border: Border.all(
                                      color: const Color(0xFF6C63FF).withOpacity(0.3),
                                      width: 2,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        exp['title']!,
                                        style: const TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF6C63FF),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        exp['company']!,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        exp['period']!,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Colors.white54,
                                        ),
                                      ),
                                      const SizedBox(height: 15),
                                      Text(
                                        exp['description']!,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          color: Colors.white70,
                                          height: 1.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                );
              },
            );
          }),
        ],
      ),
    ));
  }
}

// Contact Section
class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1200;

    return Container(
      padding: EdgeInsets.symmetric(
        vertical: isMobile ? 60 : 100,
        horizontal: isMobile ? 20 : 40,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF6C63FF).withOpacity(0.1),
            const Color(0xFF0A0E27),
          ],
        ),
      ),
      child: Column(
        children: [
          SectionTitle(title: 'Get In Touch'),
          SizedBox(height: isMobile ? 30 : 50),
          Container(
            constraints: BoxConstraints(maxWidth: isTablet ? 600 : 800),
            child: Column(
              children: [
                if (!isMobile)
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'Your Name',
                            labelStyle: const TextStyle(color: Colors.white54),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: const BorderSide(color: Color(0xFF6C63FF)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 2),
                            ),
                          ),
                        ),
                      ),
                           SizedBox(width: 20),
                        Expanded(
                          child: TextField(
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              labelText: 'Your Email',
                              labelStyle: const TextStyle(color: Colors.white54),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: const BorderSide(color: Color(0xFF6C63FF)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 2),
                              ),
                            ),
                          ),
                        )
                      ],
                    ),
                if (isMobile)
                  Column(
                    children: [
                      TextField(
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Your Name',
                          labelStyle: const TextStyle(color: Colors.white54),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(color: Color(0xFF6C63FF)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Your Email',
                          labelStyle: const TextStyle(color: Colors.white54),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(color: Color(0xFF6C63FF)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 2),
                          ),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 20),
                TextField(
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Subject',
                    labelStyle: const TextStyle(color: Colors.white54),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: Color(0xFF6C63FF)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  style: const TextStyle(color: Colors.white),
                  maxLines: 5,
                  decoration: InputDecoration(
                    labelText: 'Message',
                    labelStyle: const TextStyle(color: Colors.white54),
                    alignLabelWithHint: true,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: Color(0xFF6C63FF)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                GlowingButton(
                  text: 'Send Message',
                  onPressed: () {},
                  color: const Color(0xFF6C63FF),
                ),
                const SizedBox(height: 40),
                Wrap(
                  spacing: isMobile ? 10 : 20,
                  runSpacing: isMobile ? 10 : 20,
                  alignment: WrapAlignment.center,
                  children: [
                    SocialButton(icon: Icons.email, onPressed: () {}),
                    SocialButton(icon: Icons.phone, onPressed: () {}),
                    SocialButton(icon: Icons.location_on, onPressed: () {}),
                    SocialButton(icon: Icons.link, onPressed: () {}),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Custom Widgets

class SectionTitle extends StatelessWidget {
  final String title;

  const SectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1200;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(seconds: 1),
      builder: (context, value, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              colors: [
                const Color(0xFF6C63FF),
                const Color(0xFFFF6584),
                const Color(0xFF6C63FF),
              ],
              stops: [0.0, value, 1.0],
            ).createShader(bounds);
          },
          child: Text(
            title,
            style: TextStyle(
              fontSize: isMobile ? 32 : isTablet ? 40 : 48,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        );
      },
    );
  }
}

class GlowingButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final Color color;

  const GlowingButton({
    super.key,
    required this.text,
    required this.onPressed,
    required this.color,
  });

  @override
  _GlowingButtonState createState() => _GlowingButtonState();
}

class _GlowingButtonState extends State<GlowingButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0, end: 10).animate(_animationController);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(0.6),
                blurRadius: _animation.value + 10,
                spreadRadius: _animation.value,
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: widget.onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.color,
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 30 : 40,
                vertical: isMobile ? 15 : 20,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: Text(
              widget.text,
              style: TextStyle(
                fontSize: isMobile ? 14 : 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        );
      },
    );
  }
}

class AnimatedChip extends StatelessWidget {
  final String label;

  const AnimatedChip({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 15 : 20,
        vertical: isMobile ? 8 : 10,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: const LinearGradient(
          colors: [Color(0xFF6C63FF), Color(0xFFFF6584)],
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: isMobile ? 12 : 14,
        ),
      ),
    );
  }
}

class SkillCard extends StatefulWidget {
  final String name;
  final double level;
  final Color color;

  const SkillCard({
    super.key,
    required this.name,
    required this.level,
    required this.color,
  });

  @override
  _SkillCardState createState() => _SkillCardState();
}

class _SkillCardState extends State<SkillCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: widget.level).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Container(
      padding: EdgeInsets.all(isMobile ? 15 : 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: const Color(0xFF1E2451),
        border: Border.all(
          color: widget.color.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            widget.name,
            style: TextStyle(
              fontSize: isMobile ? 16 : 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: isMobile ? 15 : 20),
          AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: _animation.value,
                    strokeWidth: isMobile ? 6 : 8,
                    backgroundColor: Colors.white12,
                    valueColor: AlwaysStoppedAnimation<Color>(widget.color),
                  ),
                  Text(
                    '${(_animation.value * 100).toInt()}%',
                    style: TextStyle(
                      fontSize: isMobile ? 14 : 16,
                      fontWeight: FontWeight.bold,
                      color: widget.color,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class ProjectCard extends StatelessWidget {
  final Map<String, dynamic> project;
  final bool isHovered;

  const ProjectCard({
    super.key,
    required this.project,
    required this.isHovered,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Padding(
      padding: EdgeInsets.all(isMobile ? 15 : 30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            transform: Matrix4.identity()
              ..scale(isHovered ? 1.2 : 1.0),
            child: Icon(
              project['icon'] as IconData,
              size: isMobile ? 40 : 60,
              color: Colors.white,
            ),
          ),
          SizedBox(height: isMobile ? 10 : 20),
          Text(
            project['title'] as String,
            style: TextStyle(
              fontSize: isMobile ? 18 : 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: isMobile ? 8 : 10),
          Text(
            project['description'] as String,
            style: TextStyle(
              fontSize: isMobile ? 12 : 14,
              color: Colors.white70,
            ),
          ),
          SizedBox(height: isMobile ? 15 : 20),
          Wrap(
            spacing: isMobile ? 6 : 8,
            children: (project['tech'] as List<String>).map((tech) {
              return Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 8 : 12,
                  vertical: isMobile ? 4 : 6,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  color: Colors.white.withOpacity(0.2),
                ),
                child: Text(
                  tech,
                  style: TextStyle(
                    fontSize: isMobile ? 10 : 12,
                    color: Colors.white,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class SocialButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const SocialButton({
    super.key,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon),
      iconSize: isMobile ? 24 : 30,
      color: const Color(0xFF6C63FF),
      style: IconButton.styleFrom(
        backgroundColor: const Color(0xFF1E2451),
        shape: const CircleBorder(),
        padding: EdgeInsets.all(isMobile ? 10 : 15),
      ),
    );
  }
}

class MobileMenuOverlay extends StatelessWidget {
  final List<String> navItems;
  final int selectedIndex;
  final Function(int) onItemSelected;

  const MobileMenuOverlay({
    super.key,
    required this.navItems,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0A0E27).withOpacity(0.95),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: navItems.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            return GestureDetector(
              onTap: () => onItemSelected(index),
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  color: selectedIndex == index
                      ? const Color(0xFF6C63FF)
                      : Colors.transparent,
                ),
                child: Text(
                  item,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: selectedIndex == index
                        ? Colors.white
                        : Colors.white70,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

// Animated Text Widget
class AnimatedTextKit extends StatefulWidget {
  final String text;
  final TextStyle textStyle;

  const AnimatedTextKit({
    super.key,
    required this.text,
    required this.textStyle,
  });

  @override
  _AnimatedTextKitState createState() => _AnimatedTextKitState();
}

class _AnimatedTextKitState extends State<AnimatedTextKit>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.scale(
          scale: _animation.value,
          child: Text(
            widget.text,
            style: widget.textStyle,
          ),
        );
      },
    );
  }
}

// Typewriter Animation
class TypewriterAnimatedText extends StatefulWidget {
  final String text;
  final TextStyle textStyle;

  const TypewriterAnimatedText({
    super.key,
    required this.text,
    required this.textStyle,
  });

  @override
  _TypewriterAnimatedTextState createState() => _TypewriterAnimatedTextState();
}

class _TypewriterAnimatedTextState extends State<TypewriterAnimatedText> {
  String _displayedText = '';
  Timer? _timer;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _startTyping();
  }

  void _startTyping() {
    _timer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (_currentIndex < widget.text.length) {
        setState(() {
          _displayedText += widget.text[_currentIndex];
          _currentIndex++;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _displayedText,
      style: widget.textStyle,
    );
  }
}
import 'dart:async';

import 'package:car_parts_app/core/appRoutes/app_routes.dart';
import 'package:car_parts_app/presentation/category/bloc/category_bloc.dart';
import 'package:car_parts_app/presentation/home/widget/search_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shimmer/shimmer.dart';

import 'package:car_parts_app/core/injector/injector.dart';
import 'package:car_parts_app/data/data_source/local/auth_local_datasource.dart';

class CategoryPages extends StatefulWidget {
  const CategoryPages({super.key});

  @override
  State<CategoryPages> createState() => _CategoryPagesState();
}

class _CategoryPagesState extends State<CategoryPages> {
  late final TextEditingController _searchController;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      context.read<CategoryBloc>().add(FetchCategoriesEvent(searchTerm: value));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: 75.h), // pushes it above the bottom nav
        child: FloatingActionButton.extended(
          backgroundColor: Colors.yellow,
          onPressed: () async {
            final token = await sl<AuthLocalDatasource>().getToken();
            if (!context.mounted) return;
            
            if (token != null && token.isNotEmpty) {
              context.push(AppRoutes.AddNewCategoryScreen);
            } else {
              context.push(AppRoutes.LoginPage);
            }
          },
          icon: const Icon(Icons.add, color: Colors.black),
          label: Text(
            'Add Category',
            style: GoogleFonts.montserrat(
              color: Colors.black,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Categories',
                style: GoogleFonts.montserrat(
                  fontSize: 20.sp,
                  color: Colors.white,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 20.h),

              SearchWidget(
                controller: _searchController,
                onChanged: _onSearchChanged,
              ),
              SizedBox(height: 16.h),

              Expanded(
                child: BlocBuilder<CategoryBloc, CategoryState>(
                  builder: (context, state) {
                    /// 🟡 Shimmer while loading
                    if (state is CategoryLoading) {
                      return Shimmer.fromColors(
                        baseColor: Colors.grey.shade800,
                        highlightColor: Colors.grey.shade600,
                        child: GridView.builder(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 16.w,
                                mainAxisSpacing: 16.h,
                                childAspectRatio: 1.5,
                              ),
                          itemCount: 6,
                          itemBuilder: (context, index) {
                            return LayoutBuilder(
                              builder: (context, constraints) {
                                final iconSize = constraints.maxWidth * 0.35;
                                final barWidth = constraints.maxWidth * 0.6;
                                return Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12.r),
                                    border: Border.all(
                                      color: Colors.yellow,
                                      width: 1.w,
                                    ),
                                    color: Colors.black.withOpacity(0.2),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        height: iconSize,
                                        width: iconSize,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(height: 8.h),
                                      Container(
                                        height: 14.h,
                                        width: barWidth,
                                        color: Colors.white,
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      );
                    }
                    /// ✅ Category Loaded
                    else if (state is CategoryLoaded) {
                      return GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16.w,
                          mainAxisSpacing: 16.h,
                          childAspectRatio: 1.5,
                        ),
                        itemCount: state.categories.length,
                        itemBuilder: (context, index) {
                          final category = state.categories[index];
                          return GestureDetector(
                            onTap: () {
                              context.push(
                                AppRoutes.ProductByCategoryScreen,
                                extra: category.name,
                              );
                            },
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final iconSize = constraints.maxWidth * 0.35;
                                return Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12.r),
                                    border: Border.all(
                                      color: Colors.yellow,
                                      width: 1.w,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        blurRadius: 2.r,
                                        spreadRadius: 0.r,
                                        offset: Offset(0, 1.h),
                                        color: Colors.grey,
                                      ),
                                      BoxShadow(
                                        blurRadius: 0.r,
                                        spreadRadius: 0,
                                        offset: Offset(2.w, 2.h),
                                        color: const Color(0xFF5F615E),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                  Container(
                                    height: iconSize,
                                    width: iconSize,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.yellow,
                                        width: 1.w,
                                      ),
                                    ),
                                    child: Icon(
                                      _resolveCategoryIcon(category.icon),
                                      size: iconSize * 0.55,
                                      color: Colors.yellow,
                                    ),
                                  ),
                                      SizedBox(height: 8.h),
                                      Text(
                                        category.name,
                                        textAlign: TextAlign.center,
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                        style: GoogleFonts.montserrat(
                                          fontSize: 14.sp,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      );
                    }
                    /// 🔴 Error State
                    else if (state is CategoryError) {
                      return Center(
                        child: Text(
                          state.message,
                          style: GoogleFonts.montserrat(
                            fontSize: 14.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }

                    return const SizedBox();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _resolveCategoryIcon(String iconName) {
    final key = iconName.trim();
    if (key.isEmpty) {
      return Icons.category;
    }
    final mapping = <String, IconData>{
      'Car': LucideIcons.car,
      'car': LucideIcons.car,
      'CookingPot': LucideIcons.cookie,
      'cookingpot': LucideIcons.cookie,
      'Cookingpot': LucideIcons.cookie,
      'Camera': LucideIcons.camera,
      'camera': LucideIcons.camera,
      'Home': LucideIcons.home,
      'home': LucideIcons.home,
    };
    return mapping[key] ?? mapping[key.toLowerCase()] ?? Icons.category;
  }
}

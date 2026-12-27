import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rides_sharing/components/custom_shimmer.dart';

/// Shimmer loading skeleton matching the Available Rides card layout.
class RidesLoadingSkeleton extends StatelessWidget {
  const RidesLoadingSkeleton({
    super.key,
    this.itemCount = 4,
  });

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final cs = context.theme.colorScheme;

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      itemCount: itemCount + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        if (index == 0) {
          return const CustomShimmer(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ShimmerBox(height: 18, width: 132),
                ShimmerBox(height: 14, width: 120),
              ],
            ),
          );
        }

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: const CustomShimmer(
            child: Column(
              children: [
                // Timeline + Price skeleton
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          // Departure row
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ShimmerBox(height: 16, width: 42),
                              SizedBox(width: 8),
                              ShimmerBox(
                                height: 10,
                                width: 10,
                                borderRadius:
                                    BorderRadius.all(Radius.circular(99)),
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ShimmerBox(height: 14, width: 92),
                                    SizedBox(height: 6),
                                    ShimmerBox(height: 11, width: 140),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          // Duration / via row
                          Row(
                            children: [
                              ShimmerBox(height: 11, width: 38),
                              SizedBox(width: 16),
                              ShimmerBox(height: 22, width: 2),
                              SizedBox(width: 14),
                              ShimmerBox(
                                height: 18,
                                width: 108,
                                borderRadius:
                                    BorderRadius.all(Radius.circular(99)),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          // Arrival row
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ShimmerBox(height: 16, width: 42),
                              SizedBox(width: 8),
                              ShimmerBox(
                                height: 10,
                                width: 10,
                                borderRadius:
                                    BorderRadius.all(Radius.circular(99)),
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ShimmerBox(height: 14, width: 104),
                                    SizedBox(height: 6),
                                    ShimmerBox(height: 11, width: 130),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 12),
                    // Price & seats skeleton
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        ShimmerBox(height: 22, width: 64),
                        SizedBox(height: 8),
                        ShimmerBox(height: 12, width: 58),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 14),
                Divider(height: 1),
                SizedBox(height: 12),
                // Driver row skeleton
                Row(
                  children: [
                    ShimmerBox(
                      height: 40,
                      width: 40,
                      borderRadius: BorderRadius.all(Radius.circular(99)),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ShimmerBox(height: 14, width: 124),
                          SizedBox(height: 6),
                          ShimmerBox(height: 11, width: 110),
                        ],
                      ),
                    ),
                    ShimmerBox(
                      height: 22,
                      width: 68,
                      borderRadius: BorderRadius.all(Radius.circular(99)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

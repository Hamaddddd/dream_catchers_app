import 'package:flutter/material.dart';

import 'app_colors.dart';

class TextStyles{
static const TextStyles instance =TextStyles();
const TextStyles();

static const TextStyle postsTitle = TextStyle(
  fontSize: 20,
  fontWeight: FontWeight.w400,
  color: AppColors.black,
);

static const TextStyle appNameDream = TextStyle(
  fontSize: 48,
  fontWeight: FontWeight.w900,
  color: AppColors.primary,
  fontStyle: FontStyle.italic,
  letterSpacing: -1.0,
);

static const TextStyle appNameCatchers = TextStyle(
  fontSize: 48,
  fontWeight: FontWeight.w900,
  color: AppColors.primary,
  fontStyle: FontStyle.italic,
  letterSpacing: -1.0,
);

static const TextStyle tagline = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w500,
  color: AppColors.textGray,
);

static const TextStyle buttonText = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w600,
  color: AppColors.primary,
);

static const TextStyle footerNormal = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w400,
  color: AppColors.black,
);

static const TextStyle footerLink = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w600,
  color: AppColors.buttonBlue,
);

static const TextStyle screenTitle = TextStyle(
  fontSize: 32,
  fontWeight: FontWeight.w800,
  color: AppColors.black,
  letterSpacing: -0.5,
);

static const TextStyle screenSubtitle = TextStyle(
  fontSize: 15,
  fontWeight: FontWeight.w400,
  color: AppColors.textGray,
  height: 1.4,
);

static const TextStyle inputLabel = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w600,
  color: AppColors.black,
);

static const TextStyle chipSelectedText = TextStyle(
  fontSize: 15,
  fontWeight: FontWeight.bold,
  color: AppColors.primary,
);

static const TextStyle chipUnselectedText = TextStyle(
  fontSize: 15,
  fontWeight: FontWeight.w500,
  color: AppColors.black,
);

static const TextStyle postUsername = TextStyle(
  fontSize: 15,
  fontWeight: FontWeight.w700,
  color: AppColors.black,
);

static const TextStyle postTimestamp = TextStyle(
  fontSize: 13,
  fontWeight: FontWeight.w400,
  color: AppColors.textGray,
);

static const TextStyle postBody = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w400,
  color: AppColors.black,
  height: 1.5,
);

static const TextStyle postInteractionCount = TextStyle(
  fontSize: 13,
  fontWeight: FontWeight.w500,
  color: AppColors.textGray,
);

static const TextStyle sectionTitle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w700,
  color: AppColors.black,
);

static const TextStyle createPostHint = TextStyle(
  fontSize: 15,
  fontWeight: FontWeight.w400,
  color: AppColors.textGray,
);

static const TextStyle filterChipText = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w600,
);
}
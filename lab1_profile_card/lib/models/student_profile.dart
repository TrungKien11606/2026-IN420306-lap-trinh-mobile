/// Data model holding student information displayed on the Profile Card.
/// Edit [StudentProfile.sample] to change name, faculty, course, or images.
class StudentProfile {
  final String fullName;
  final String faculty;
  final String school;
  final String course;
  final String avatarAsset;
  final String schoolLogoAsset;

  const StudentProfile({
    required this.fullName,
    required this.faculty,
    required this.school,
    required this.course,
    required this.avatarAsset,
    required this.schoolLogoAsset,
  });

  static const StudentProfile sample = StudentProfile(
    fullName: 'Trung Kiên',
    faculty: 'Khoa Công nghệ và Kỹ thuật',
    school: 'Trường Đại học Đồng Tháp',
    course: 'Lập trình ứng dụng cho mobile',
    avatarAsset: 'hinhanh/2aOboRKpGmuCYEslT35HiPnWpBnzR0QIcnln4GEC.jpg',
    schoolLogoAsset: 'hinhanh/Đại_học_Đồng_Tháp.png',
  );
}

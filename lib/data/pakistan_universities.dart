/// Curated Pakistan universities for signup/profile selection.
///
/// The student-email domain is the institution's main `.edu.pk`
/// domain. Students may still type an unlisted institute manually;
/// this list only makes the common choices consistent and searchable.
class PakistanUniversity {
  const PakistanUniversity({
    required this.name,
    required this.city,
    required this.studentEmailDomain,
  });

  final String name;
  final String city;
  final String studentEmailDomain;

  String get label => '$name — $city';

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) ||
        city.toLowerCase().contains(q) ||
        studentEmailDomain.contains(q);
  }
}

const pakistanUniversities = <PakistanUniversity>[
  PakistanUniversity(
    name: 'COMSATS University Islamabad',
    city: 'Islamabad',
    studentEmailDomain: 'comsats.edu.pk',
  ),
  PakistanUniversity(
    name: 'COMSATS University Sahiwal Campus',
    city: 'Sahiwal',
    studentEmailDomain: 'cuisahiwal.edu.pk',
  ),
  PakistanUniversity(
    name: 'National University of Sciences and Technology',
    city: 'Islamabad',
    studentEmailDomain: 'nust.edu.pk',
  ),
  PakistanUniversity(
    name: 'Lahore University of Management Sciences',
    city: 'Lahore',
    studentEmailDomain: 'lums.edu.pk',
  ),
  PakistanUniversity(
    name: 'FAST National University',
    city: 'Islamabad',
    studentEmailDomain: 'nu.edu.pk',
  ),
  PakistanUniversity(
    name: 'University of Engineering and Technology',
    city: 'Lahore',
    studentEmailDomain: 'uet.edu.pk',
  ),
  PakistanUniversity(
    name: 'University of the Punjab',
    city: 'Lahore',
    studentEmailDomain: 'pu.edu.pk',
  ),
  PakistanUniversity(
    name: 'Government College University',
    city: 'Lahore',
    studentEmailDomain: 'gcu.edu.pk',
  ),
  PakistanUniversity(
    name: 'University of Central Punjab',
    city: 'Lahore',
    studentEmailDomain: 'ucp.edu.pk',
  ),
  PakistanUniversity(
    name: 'University of Management and Technology',
    city: 'Lahore',
    studentEmailDomain: 'umt.edu.pk',
  ),
  PakistanUniversity(
    name: 'University of Lahore',
    city: 'Lahore',
    studentEmailDomain: 'uol.edu.pk',
  ),
  PakistanUniversity(
    name: 'Superior University',
    city: 'Lahore',
    studentEmailDomain: 'superior.edu.pk',
  ),
  PakistanUniversity(
    name: 'Kinnaird College for Women',
    city: 'Lahore',
    studentEmailDomain: 'kinnaird.edu.pk',
  ),
  PakistanUniversity(
    name: 'Forman Christian College',
    city: 'Lahore',
    studentEmailDomain: 'fccollege.edu.pk',
  ),
  PakistanUniversity(
    name: 'Information Technology University',
    city: 'Lahore',
    studentEmailDomain: 'itu.edu.pk',
  ),
  PakistanUniversity(
    name: 'University of Engineering and Technology',
    city: 'Taxila',
    studentEmailDomain: 'uettaxila.edu.pk',
  ),
  PakistanUniversity(
    name: 'Air University',
    city: 'Islamabad',
    studentEmailDomain: 'au.edu.pk',
  ),
  PakistanUniversity(
    name: 'Bahria University',
    city: 'Islamabad',
    studentEmailDomain: 'bahria.edu.pk',
  ),
  PakistanUniversity(
    name: 'International Islamic University',
    city: 'Islamabad',
    studentEmailDomain: 'iiui.edu.pk',
  ),
  PakistanUniversity(
    name: 'Quaid-i-Azam University',
    city: 'Islamabad',
    studentEmailDomain: 'qau.edu.pk',
  ),
  PakistanUniversity(
    name: 'Allama Iqbal Open University',
    city: 'Islamabad',
    studentEmailDomain: 'aiou.edu.pk',
  ),
  PakistanUniversity(
    name: 'Virtual University of Pakistan',
    city: 'Lahore',
    studentEmailDomain: 'vu.edu.pk',
  ),
  PakistanUniversity(
    name: 'Riphah International University',
    city: 'Islamabad',
    studentEmailDomain: 'riphah.edu.pk',
  ),
  PakistanUniversity(
    name: 'SZABIST University',
    city: 'Karachi',
    studentEmailDomain: 'szabist.edu.pk',
  ),
  PakistanUniversity(
    name: 'Institute of Business Administration',
    city: 'Karachi',
    studentEmailDomain: 'iba.edu.pk',
  ),
  PakistanUniversity(
    name: 'University of Karachi',
    city: 'Karachi',
    studentEmailDomain: 'uok.edu.pk',
  ),
  PakistanUniversity(
    name: 'NED University of Engineering and Technology',
    city: 'Karachi',
    studentEmailDomain: 'neduet.edu.pk',
  ),
  PakistanUniversity(
    name: 'Mehran University of Engineering and Technology',
    city: 'Jamshoro',
    studentEmailDomain: 'muet.edu.pk',
  ),
  PakistanUniversity(
    name: 'University of Sindh',
    city: 'Jamshoro',
    studentEmailDomain: 'usindh.edu.pk',
  ),
  PakistanUniversity(
    name: 'Shah Abdul Latif University',
    city: 'Khairpur',
    studentEmailDomain: 'salu.edu.pk',
  ),
  PakistanUniversity(
    name: 'Sukkur IBA University',
    city: 'Sukkur',
    studentEmailDomain: 'iba-suk.edu.pk',
  ),
  PakistanUniversity(
    name: 'University of Peshawar',
    city: 'Peshawar',
    studentEmailDomain: 'uop.edu.pk',
  ),
  PakistanUniversity(
    name: 'University of Engineering and Technology',
    city: 'Peshawar',
    studentEmailDomain: 'uetpeshawar.edu.pk',
  ),
  PakistanUniversity(
    name: 'Institute of Management Sciences',
    city: 'Peshawar',
    studentEmailDomain: 'imsciences.edu.pk',
  ),
  PakistanUniversity(
    name: 'Hazara University',
    city: 'Mansehra',
    studentEmailDomain: 'hu.edu.pk',
  ),
  PakistanUniversity(
    name: 'Abdul Wali Khan University',
    city: 'Mardan',
    studentEmailDomain: 'awkum.edu.pk',
  ),
  PakistanUniversity(
    name: 'University of Malakand',
    city: 'Chakdara',
    studentEmailDomain: 'uom.edu.pk',
  ),
  PakistanUniversity(
    name: 'Gomal University',
    city: 'Dera Ismail Khan',
    studentEmailDomain: 'gu.edu.pk',
  ),
  PakistanUniversity(
    name: 'Bahauddin Zakariya University',
    city: 'Multan',
    studentEmailDomain: 'bzu.edu.pk',
  ),
  PakistanUniversity(
    name: 'Islamia University of Bahawalpur',
    city: 'Bahawalpur',
    studentEmailDomain: 'iub.edu.pk',
  ),
  PakistanUniversity(
    name: 'University of Gujrat',
    city: 'Gujrat',
    studentEmailDomain: 'uog.edu.pk',
  ),
  PakistanUniversity(
    name: 'University of Agriculture',
    city: 'Faisalabad',
    studentEmailDomain: 'uaf.edu.pk',
  ),
  PakistanUniversity(
    name: 'Government College University',
    city: 'Faisalabad',
    studentEmailDomain: 'gcuf.edu.pk',
  ),
  PakistanUniversity(
    name: 'University of Sargodha',
    city: 'Sargodha',
    studentEmailDomain: 'uos.edu.pk',
  ),
  PakistanUniversity(
    name: 'University of Sahiwal',
    city: 'Sahiwal',
    studentEmailDomain: 'uosahiwal.edu.pk',
  ),
  PakistanUniversity(
    name: 'University of Okara',
    city: 'Okara',
    studentEmailDomain: 'uoo.edu.pk',
  ),
  PakistanUniversity(
    name: 'Fatima Jinnah Women University',
    city: 'Rawalpindi',
    studentEmailDomain: 'fjwu.edu.pk',
  ),
  PakistanUniversity(
    name: 'PMAS Arid Agriculture University',
    city: 'Rawalpindi',
    studentEmailDomain: 'uaar.edu.pk',
  ),
  PakistanUniversity(
    name: 'Rawalpindi Women University',
    city: 'Rawalpindi',
    studentEmailDomain: 'rwu.edu.pk',
  ),
  PakistanUniversity(
    name: 'University of Haripur',
    city: 'Haripur',
    studentEmailDomain: 'uoh.edu.pk',
  ),
  PakistanUniversity(
    name: 'University of Balochistan',
    city: 'Quetta',
    studentEmailDomain: 'uob.edu.pk',
  ),
  PakistanUniversity(
    name: 'BUITEMS',
    city: 'Quetta',
    studentEmailDomain: 'buitms.edu.pk',
  ),
  PakistanUniversity(
    name: 'Sardar Bahadur Khan Women University',
    city: 'Quetta',
    studentEmailDomain: 'sbkwu.edu.pk',
  ),
  PakistanUniversity(
    name: 'Lasbela University of Agriculture, Water and Marine Sciences',
    city: 'Uthal',
    studentEmailDomain: 'luawms.edu.pk',
  ),
  PakistanUniversity(
    name: 'Mirpur University of Science and Technology',
    city: 'Mirpur',
    studentEmailDomain: 'must.edu.pk',
  ),
  PakistanUniversity(
    name: 'University of Azad Jammu and Kashmir',
    city: 'Muzaffarabad',
    studentEmailDomain: 'ajku.edu.pk',
  ),
  PakistanUniversity(
    name: 'Karakoram International University',
    city: 'Gilgit',
    studentEmailDomain: 'kiu.edu.pk',
  ),
  PakistanUniversity(
    name: 'University of Baltistan',
    city: 'Skardu',
    studentEmailDomain: 'uobs.edu.pk',
  ),
  PakistanUniversity(
    name: 'Women University',
    city: 'Multan',
    studentEmailDomain: 'wum.edu.pk',
  ),
  PakistanUniversity(
    name: 'Emerson University',
    city: 'Multan',
    studentEmailDomain: 'eum.edu.pk',
  ),
  PakistanUniversity(
    name: 'Cholistan University of Veterinary and Animal Sciences',
    city: 'Bahawalpur',
    studentEmailDomain: 'cua.edu.pk',
  ),
  PakistanUniversity(
    name: 'Khwaja Fareed University of Engineering and Information Technology',
    city: 'Rahim Yar Khan',
    studentEmailDomain: 'kfueit.edu.pk',
  ),
  PakistanUniversity(
    name: 'University of Turbat',
    city: 'Turbat',
    studentEmailDomain: 'uot.edu.pk',
  ),
  PakistanUniversity(
    name: 'University of Gwadar',
    city: 'Gwadar',
    studentEmailDomain: 'ug.edu.pk',
  ),
  PakistanUniversity(
    name: 'Sindh Madressatul Islam University',
    city: 'Karachi',
    studentEmailDomain: 'smiu.edu.pk',
  ),
  PakistanUniversity(
    name: 'DHA Suffa University',
    city: 'Karachi',
    studentEmailDomain: 'dsu.edu.pk',
  ),
  PakistanUniversity(
    name: 'Iqra University',
    city: 'Karachi',
    studentEmailDomain: 'iqra.edu.pk',
  ),
  PakistanUniversity(
    name: 'Hamdard University',
    city: 'Karachi',
    studentEmailDomain: 'hamdard.edu.pk',
  ),
  PakistanUniversity(
    name: 'Ziauddin University',
    city: 'Karachi',
    studentEmailDomain: 'zu.edu.pk',
  ),
  PakistanUniversity(
    name: 'Dow University of Health Sciences',
    city: 'Karachi',
    studentEmailDomain: 'duhs.edu.pk',
  ),
  PakistanUniversity(
    name: 'Jinnah Sindh Medical University',
    city: 'Karachi',
    studentEmailDomain: 'jsmu.edu.pk',
  ),
  PakistanUniversity(
    name: 'Liaquat University of Medical and Health Sciences',
    city: 'Jamshoro',
    studentEmailDomain: 'lumhs.edu.pk',
  ),
  PakistanUniversity(
    name: 'Peoples University of Medical and Health Sciences',
    city: 'Nawabshah',
    studentEmailDomain: 'pums.edu.pk',
  ),
  PakistanUniversity(
    name: 'Quaid-e-Awam University of Engineering, Science and Technology',
    city: 'Nawabshah',
    studentEmailDomain: 'quest.edu.pk',
  ),
];

List<PakistanUniversity> searchPakistanUniversities(String query) =>
    pakistanUniversities.where((u) => u.matches(query)).toList();

PakistanUniversity? pakistanUniversityForEmail(String email) {
  final domain = email.trim().toLowerCase().split('@').lastOrNull;
  if (domain == null || domain.isEmpty) return null;
  for (final university in pakistanUniversities) {
    if (domain == university.studentEmailDomain ||
        domain.endsWith('.${university.studentEmailDomain}')) {
      return university;
    }
  }
  return null;
}

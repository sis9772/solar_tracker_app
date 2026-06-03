import 'package:flutter/material.dart';
import '../core/theme.dart';

class SettingView extends StatelessWidget {
  const SettingView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Setting', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 30),

          // 설정 메인 카드 영역 (탭 컨트롤러 포함)
          DefaultTabController(
            length: 3,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. 상단 탭바
                  Padding(
                    padding: const EdgeInsets.only(left: 32, top: 16, right: 32),
                    child: TabBar(
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      indicatorColor: AppTheme.primaryBlue,
                      indicatorWeight: 3,
                      labelColor: AppTheme.primaryBlue,
                      unselectedLabelColor: AppTheme.textSecondary,
                      labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
                      dividerColor: const Color(0xFFE2E8F0),
                      tabs: const [
                        Tab(text: 'Edit Profile', height: 50),
                        Tab(text: 'Preferences', height: 50),
                        Tab(text: 'Security', height: 50),
                      ],
                    ),
                  ),

                  // 2. 탭별 컨텐츠 (Edit Profile만 구현, 나머지는 PlaceHolder)
                  SizedBox(
                    height: 600, // 컨텐츠 영역의 대략적인 높이 고정
                    child: TabBarView(
                      children: [
                        _buildEditProfileTab(),
                        const Center(child: Text('Preferences Settings', style: TextStyle(color: AppTheme.textSecondary))),
                        const Center(child: Text('Security Settings', style: TextStyle(color: AppTheme.textSecondary))),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Edit Profile 탭 내부 컨텐츠 빌더
  Widget _buildEditProfileTab() {
    return Padding(
      padding: const EdgeInsets.all(40.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 좌측 프로필 이미지 영역
          SizedBox(
            width: 150,
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    const CircleAvatar(
                      radius: 50,
                      backgroundColor: Color(0xFFE2E8F0), // 연한 회색 배경
                      child: Icon(Icons.person, size: 60, color: Colors.white),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: AppTheme.primaryBlue,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.edit, size: 16, color: Colors.white),
                      ),
                    )
                  ],
                ),
              ],
            ),
          ),

          // 우측 입력 폼 영역
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end, // Save 버튼 우측 정렬을 위해
              children: [
                // 2단 레이아웃 폼
                Row(
                  children: [
                    Expanded(child: _buildTextField('Your Name', 'Charlene Reed')),
                    const SizedBox(width: 24),
                    Expanded(child: _buildTextField('User Name', 'Charlene Reed')),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(child: _buildTextField('Email', 'charlenereed@gmail.com')),
                    const SizedBox(width: 24),
                    Expanded(child: _buildTextField('Password', '**********', isPassword: true)),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(child: _buildTextField('Date of Birth', '25 January 1990', suffixIcon: Icons.keyboard_arrow_down)),
                    const SizedBox(width: 24),
                    Expanded(child: _buildTextField('Present Address', 'San Jose, California, USA')),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(child: _buildTextField('Permanent Address', 'San Jose, California, USA')),
                    const SizedBox(width: 24),
                    Expanded(child: _buildTextField('City', 'San Jose')),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(child: _buildTextField('Postal Code', '45962')),
                    const SizedBox(width: 24),
                    Expanded(child: _buildTextField('Country', 'USA')),
                  ],
                ),

                const Spacer(),

                // Save 버튼
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Save', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  // 커스텀 텍스트 필드 빌더 (라벨 + 입력창)
  Widget _buildTextField(String label, String placeholder, {bool isPassword = false, IconData? suffixIcon}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary)),
        const SizedBox(height: 8),
        TextField(
          obscureText: isPassword,
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: const TextStyle(color: AppTheme.textSecondary, fontSize: 14),
            suffixIcon: suffixIcon != null ? Icon(suffixIcon, color: AppTheme.textSecondary) : null,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppTheme.primaryBlue, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
extends RefCounted

# Each Vector4 records foot pivot x/y and sword grip x/y in the 600-unit proof.
const STRIDE := [
	Vector4(85,146,124,59),Vector4(235,147,265,69),Vector4(376,147,406,66),Vector4(522,147,564,41),
	Vector4(84,293,123,202),Vector4(234,292,261,206),Vector4(376,293,405,216),Vector4(522,292,564,192),
	Vector4(83,441,109,369),Vector4(235,440,250,377),Vector4(380,440,411,369),Vector4(531,440,545,377),
	Vector4(81,599,83,530),Vector4(231,599,234,530),Vector4(382,599,384,531),Vector4(529,599,530,532)
]
const AIR := [
	Vector4(89,148,93,90),Vector4(223,146,194,107),Vector4(376,147,350,80),Vector4(515,133,503,57),
	Vector4(85,254,51,210),Vector4(233,291,191,212),Vector4(380,296,410,213),Vector4(519,297,483,256),
	Vector4(86,445,76,361),Vector4(232,445,240,373),Vector4(380,417,393,319),Vector4(524,445,512,435),
	Vector4(87,599,95,540),Vector4(230,599,229,540),Vector4(373,599,350,541),Vector4(521,599,534,541)
]
const STRIKE := [
	Vector4(86,146,86,82),Vector4(228,146,243,64),Vector4(373,146,417,61),Vector4(521,146,587,49),
	Vector4(86,297,86,232),Vector4(226,296,201,236),Vector4(375,296,419,186),Vector4(527,296,570,160),
	Vector4(86,445,87,382),Vector4(227,445,205,337),Vector4(376,445,365,306),Vector4(517,445,589,359),
	Vector4(73,598,129,508),Vector4(224,598,256,506),Vector4(374,598,402,517),Vector4(527,598,532,530)
]

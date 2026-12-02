import 'app_models.dart';

class SampleDiseases {
  SampleDiseases._();

  static final List<DiseaseDiagnosis> presets = [
    const DiseaseDiagnosis(
      id: 'd1',
      cropNameEn: 'Rice (Oryza sativa)',
      cropNameBn: 'ধান (ব্রি ধান৫১)',
      diseaseNameEn: 'Rice Blast (Magnaporthe oryzae)',
      diseaseNameBn: 'ধানের ব্লাস্ট রোগ (ছত্রাকজনিত)',
      confidence: 0.964,
      severity: SeverityLevel.severe,
      sampleCode: 'BLAST-RICE-01',
      symptomsEn: [
        'Spindle-shaped lesions with grayish-white centers and brownish-red margins',
        'Rapid lesion coalescence leading to complete leaf desiccation',
        'Neck and panicle rot in advanced stages causing chaffy grains'
      ],
      symptomsBn: [
        'পাতায় চোখের আকৃতির বা মাকু আকৃতির দাগ, যার কেন্দ্র সাদাটে-ধূসর এবং কিনারা বাদামি',
        'দাগগুলো দ্রুত একত্রিত হয়ে পুরো পাতা শুকিয়ে ফেলে',
        'শীষের গোড়ায় আক্রমণ হলে শীষ ভেঙে পড়ে এবং ধান চিটা হয়ে যায়'
      ],
      chemicalTreatmentEn: 'Spray Tricyclazole 75 WP (Trooper / Autostin) @ 1.0 g/L or Kasugamycin @ 1.5 ml/L during late afternoon.',
      chemicalTreatmentBn: 'তীব্র আক্রমণে ট্রাইসাইক্লাজোল ৭৫ ডব্লিউপি (যেমন ট্রপার বা অটোজল) প্রতি লিটার পানিতে ১ গ্রাম হারে অথবা কাসুগামাইসিন মিশিয়ে শেষ বিকেলে স্প্রে করুন।',
      organicTreatmentEn: 'Apply neem seed kernel extract (5%) and maintain continuous shallow standing water in field.',
      organicTreatmentBn: 'নিম বীজের নির্যাসের দ্রবণ (৫%) স্প্রে করুন এবং জমিতে সর্বদা ২-৩ ইঞ্চি হালকা পানি ধরে রাখুন।',
      preventionEn: 'Avoid excessive top-dressing of Urea. Balanced application of Potassium (MoP) and Silicon fertilizers.',
      preventionBn: 'অতিরিক্ত ইউরিয়া প্রয়োগ বন্ধ রাখুন। জমি তৈরির সময় ও বৃদ্ধির শুরুতে সুষম পটাশ (এমওপি) ও জিপসাম ব্যবহার করুন।',
    ),
    const DiseaseDiagnosis(
      id: 'd2',
      cropNameEn: 'Potato (Solanum tuberosum)',
      cropNameBn: 'আলু (ডায়মন্ড জাত)',
      diseaseNameEn: 'Late Blight (Phytophthora infestans)',
      diseaseNameBn: 'আলুর নাবি ধসা রোগ (লেইট ব্লাইট)',
      confidence: 0.948,
      severity: SeverityLevel.severe,
      sampleCode: 'LBLIGHT-POTATO-02',
      symptomsEn: [
        'Water-soaked dark green to purplish-black lesions expanding on leaf edges',
        'White fuzzy fungal growth visible on the underside of leaves during high humidity',
        'Foul decaying smell and rapid collapse of potato foliage in cold foggy weather'
      ],
      symptomsBn: [
        'পাতার কিনারায় ভিজে ভিজে কালচে সবুজ বা কালচে বাদামি দাগ তৈরি হয়',
        'কুয়াশা ও আর্দ্র আবহাওয়ায় পাতার নিচের অংশে সাদা পাউডারের মতো ছত্রাকের জীবাণু দেখা যায়',
        'পাতা পচে তীব্র গন্ধ বের হয় এবং মাত্র ২-৩ দিনের মধ্যে পুরো আলুর খেত পুড়ে যাওয়ার মতো কালো হয়ে যায়'
      ],
      chemicalTreatmentEn: 'Preventative spray with Mancozeb (Dithane M-45) @ 2.5 g/L; Curative spray with Metalaxyl + Mancozeb (Ridomil Gold) @ 2.0 g/L.',
      chemicalTreatmentBn: 'কুয়াশা পড়ার সাথে সাথে প্রতি লিটার পানিতে ২.৫ গ্রাম ম্যানকোজেব (ডাইথেন এম-৪৫) মিশিয়ে ৭ দিন পর পর স্প্রে করুন। আক্রমণ দেখা দিলে রিডোমিল গোল্ড ২ গ্রাম/লিটার পানিতে মিশিয়ে স্প্রে করতে হবে।',
      organicTreatmentEn: 'Spray fermented cow dung filtrate or Bordeaux mixture (1%) and strictly rogue out diseased plants.',
      organicTreatmentBn: 'বোর্দো মিক্সচার (১%) অথবা রসুন ও আদার রস স্প্রে করুন এবং আক্রান্ত গাছ দ্রুত তুলে মাটির নিচে পুঁতে ফেলুন।',
      preventionEn: 'Plant certified disease-free tubers; avoid furrow flooding; monitor cold-fog alerts.',
      preventionBn: 'প্রত্যয়িত সুস্থ বীজ ব্যবহার করুন; আলুর ভেলিতে পানি জমতে দেবেন না; আবহাওয়ার কুয়াশা সতর্কবার্তা লক্ষ্য রাখুন।',
    ),
    const DiseaseDiagnosis(
      id: 'd3',
      cropNameEn: 'Rice (Oryza sativa)',
      cropNameBn: 'ধান (ব্রি ধান২৮)',
      diseaseNameEn: 'Bacterial Leaf Blight (Xanthomonas oryzae)',
      diseaseNameBn: 'ধানের ব্যাকটেরিয়াজনিত পাতা পোড়া রোগ (বিএলবি)',
      confidence: 0.923,
      severity: SeverityLevel.moderate,
      sampleCode: 'BLB-RICE-03',
      symptomsEn: [
        'Water-soaked to yellowish-white wavy stripes starting from leaf tips and margins',
        'Bacterial ooze droplets visible in early morning dew',
        'Leaves turn bleached-white or straw-colored and roll up'
      ],
      symptomsBn: [
        'পাতার ডগা বা কিনারা থেকে ঢেউ খেলানো হলুদ বা সাদাটে দাগ নিচের দিকে অগ্রসর হয়',
        'সকালের কুয়াশায় পাতার গায়ে ব্যাকটেরিয়ার আঠালো ফোঁটা বা পুঁজ জমা হয়',
        'আক্রান্ত অংশ ধীরে ধীরে খড়ের মতো সাদা হয়ে শুকিয়ে কুঁকড়ে যায়'
      ],
      chemicalTreatmentEn: 'Drain field water immediately. Top-dress 5 kg MOP (Potash) and 1 kg Gypsum per Bigha (33 decimals).',
      chemicalTreatmentBn: 'জমির পানি অবিলম্বে বের করে দিন। প্রতি বিঘায় (৩৩ শতাংশ) ৫ কেজি অতিরিক্ত পটাশ (এমওপি) এবং ১ কেজি জিপসাম সার উপরিপ্রয়োগ করুন।',
      organicTreatmentEn: 'Spray fresh raw cow dung extract (100g fresh dung per liter of water filtered twice).',
      organicTreatmentBn: 'তাজা গোবর পানি (প্রতি লিটার পানিতে ১০০ গ্রাম ভালো গোবর গুলে ছেঁকে নেওয়া) স্প্রে করে ব্যাকটেরিয়ার বৃদ্ধি দমন করা যায়।',
      preventionEn: 'Do not use excess nitrogen; space seedlings at least 20x15 cm for air circulation.',
      preventionBn: 'ঘন করে চারা রোপণ পরিহার করুন; ইউরিয়ার অতিরিক্ত প্রয়োগ বন্ধ রাখুন; নাইট্রোজেন ভাগ করে ব্যবহার করুন।',
    ),
    const DiseaseDiagnosis(
      id: 'd4',
      cropNameEn: 'Rice (Oryza sativa)',
      cropNameBn: 'ধান (ব্রি ধান২৯)',
      diseaseNameEn: 'Healthy Vigorous Crop (No Pathogen Detected)',
      diseaseNameBn: 'সম্পূর্ণ সুস্থ ও সতেজ ফসল (কোনো রোগের আক্রমণ নেই)',
      confidence: 0.989,
      severity: SeverityLevel.low,
      sampleCode: 'HEALTHY-04',
      symptomsEn: [
        'Uniform emerald green foliage with intact leaf cuticles',
        'Strong tillering count and healthy root system',
        'Zero necrotic lesions, bacterial streaks, or fungal spores observed'
      ],
      symptomsBn: [
        'পাতার রঙ সম্পূর্ণ গাঢ় সবুজ, কোনো পোড়া বা ছত্রাকজনিত দাগ নেই',
        'গাছের কুশির সংখ্যা স্বাভাবিক ও শিকড় সুস্থ রয়েছে',
        'কোনো ক্ষতিকর পোকার উপস্থিতি বা আক্রমণ পরিলক্ষিত হয়নি'
      ],
      chemicalTreatmentEn: 'No chemical pesticide needed. Continue standard agronomic schedule.',
      chemicalTreatmentBn: 'কোনো রাসায়নিক কীটনাশক বা ছত্রাকনাশক ব্যবহারের প্রয়োজন নেই। স্বাভাবিক পরিচর্যা চালিয়ে যান।',
      organicTreatmentEn: 'Maintain recommended water depth and light weeding.',
      organicTreatmentBn: 'পরিমিত পানির স্তর ধরে রাখুন এবং আগাছা পরিষ্কার রাখুন।',
      preventionEn: 'Monitor field sensors and follow daily DAE weather advisories.',
      preventionBn: 'মাঠের সেন্সর রিডিং ও দৈনিক আবহাওয়া সতর্কবার্তা অনুযায়ী প্রয়োজনীয় সেচ ও যত্ন বজায় রাখুন।',
    ),
  ];
}

import '../../domain/entities/camera_subject.dart';
import '../cubit/camera_stage.dart';
import 'camera_texts.dart';

const CameraTexts arabicCameraTexts = CameraTexts(
  title: 'الكاميرا',
  previewLabel: 'عرض الكاميرا',
  reviewLabel: 'الصورة الملتقطة',
  captureAction: 'التقاط صورة',
  retakeAction: 'إعادة الالتقاط',
  useAction: 'استخدام الصورة',
  nextPageAction: 'إضافة الصفحة التالية',
  nextPageHint:
      'أَو اضْغَط عَلَى إِضَافَة الصَّفْحَة التَّالِيَة إِذَا كَان هُنَاك صَفَحَات أُخْرَى.',
  retryAction: 'حاول مرة أخرى',
  messages: {
    CameraStage.opening: 'جَارٍ فَتْح الكَامِيرَا.',
    CameraStage.capturing: 'جَارٍ التِقَاط الصُّورَة. ابْقَ ثَابِتًا.',
    CameraStage.review:
        'تَم التِقَاط الصُّورَة. اضْغَط عَلَى اسْتِخْدَام الصُّورَة لِلمُتَابَعَة '
        'أَو إِعَادَة الالتِقَاط لِلمُحَاوَلَة مَرَّة أُخْرَى.',
    CameraStage.accepted: 'جَارٍ اسْتِخْدَام هَذِه الصُّورَة.',
    CameraStage.openFailed:
        'تَعَذَّر تَشْغِيل الكَامِيرَا. اضْغَط عَلَى حَاوِل مَرَّة أُخْرَى.',
    CameraStage.captureFailed:
        'تَعَذَّر التِقَاط الصُّورَة. اضْغَط عَلَى حَاوِل مَرَّة أُخْرَى.',
  },
  ready: {
    CameraSubject.text:
        'الكَامِيرَا جَاهِزَة. أَمْسِك الهَاتِف بِثَبَات وَوَجِّهْه نَحْو النَّص. '
        'ثُم اضْغَط عَلَى زِر التِقَاط صُورَة.',
    CameraSubject.currency:
        'الكَامِيرَا جَاهِزَة. افْرِد وَرَقَة النُّقُود وَوَجِّه الهَاتِف نَحْوَهَا. '
        'ثُم اضْغَط عَلَى زِر التِقَاط صُورَة.',
    CameraSubject.scene:
        'الكَامِيرَا جَاهِزَة. ارْفَع الهَاتِف وَوَجِّهْه نَحْو المَكَان أَمَامَك. '
        'ثُم اضْغَط عَلَى زِر التِقَاط صُورَة.',
  },
);

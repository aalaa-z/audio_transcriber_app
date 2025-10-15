from django.shortcuts import render
from django.views.decorators.csrf import csrf_exempt
from django.http import JsonResponse
import whisperx, tempfile, os

# تحميل الموديل مرة واحدة
MODEL = whisperx.load_model("small", device="cpu", compute_type="float32")


@csrf_exempt
def transcribe_audio(request):
    if request.method != 'POST' or 'audio' not in request.FILES:
        return JsonResponse({'error': 'Invalid request'}, status=400)

    audio_file = request.FILES['audio']
    suffix = os.path.splitext(audio_file.name)[1]

    # احفظ مؤقتًا
    with tempfile.NamedTemporaryFile(delete=False, suffix=suffix) as tmp:
        for chunk in audio_file.chunks():
            tmp.write(chunk)
        temp_path = tmp.name

    try:
        # نفّذ التفريغ
        result = MODEL.transcribe(temp_path)
        text = result.get("text", "")

    except Exception as e:
        return JsonResponse({'error': str(e)}, status=500)

    # احذف الملف المؤقت
    os.remove(temp_path)

    return JsonResponse({'transcription': text})

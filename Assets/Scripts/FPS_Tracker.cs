using System.Collections;
using System.Collections.Generic;
using TMPro;
using UnityEngine;

public class FPS_Tracker : MonoBehaviour
{

    private TextMeshPro _fpsText;

    void Start()
    {
        _fpsText = GetComponent<TextMeshPro>();
        StartCoroutine(FpsTracker());
    }

    IEnumerator FpsTracker()
    {
        _fpsText = GetComponent<TextMeshPro>();
        while (true)
        {
            _fpsText.text = "FPS: " + (1.0f / Time.deltaTime).ToString("F0");
            yield return new WaitForSeconds(0.5f);
        }
    }
}

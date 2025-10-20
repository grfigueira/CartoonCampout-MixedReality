using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class FireLightEffect : MonoBehaviour
{
    private Light _light;
    public float minIntensity = 0.5f;
    public float maxIntensity = 1.5f;
    public float speed = 1.0f;
    public float flickerAmount = 0.2f; // New variable to control the amount of flicker
    private float targetIntensity;

    void Start()
    {
        _light = GetComponent<Light>();
        targetIntensity = _light.intensity;
    }

    void Update()
    {
        float noise = Mathf.PerlinNoise(Time.time * speed, 0.0f);
        targetIntensity = Mathf.Lerp(minIntensity, maxIntensity, noise);
        targetIntensity += Random.Range(-flickerAmount, flickerAmount);
        targetIntensity = Mathf.Clamp(targetIntensity, minIntensity, maxIntensity);

        _light.intensity = Mathf.Lerp(_light.intensity, targetIntensity, Time.deltaTime * speed);
    }
}

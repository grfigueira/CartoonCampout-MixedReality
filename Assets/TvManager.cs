using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;
using UnityEngine.Video;

public class TvManager : MonoBehaviour
{
    private bool _isTvOn = false;
    private VideoPlayer _videoPlayer;
    private RawImage _rawImage;
    [SerializeField] private GameObject TvBackground;
    
    private void Start()
    {
        _videoPlayer = GetComponent<VideoPlayer>();
        _rawImage = GetComponent<RawImage>();
    }

    public void ToggleTv()
    {
        _isTvOn = !_isTvOn;
        TvBackground.SetActive(_isTvOn);
        _rawImage.enabled = _isTvOn;
        if(_isTvOn)
            _videoPlayer.Play();
        else
            _videoPlayer.Pause();
    }
}

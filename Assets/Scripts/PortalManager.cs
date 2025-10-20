using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;
using DG.Tweening;

public class PortalManager : MonoBehaviour
{
       
    private bool _isInVirtualWorld = true;
    private bool _isOpen = true;
    private Vector3 _initialScale;

    [SerializeField] private LayerMask _virtualWorldLayer;
    private int _virtualWorldLayerIndex;

    [SerializeField] private LayerMask _passthroughWorldLayer;
    private int _passthroughWorldLayerIndex;

    [SerializeField] private LayerMask _virtualSkyLayer;
    private int _virtualSkyLayerIndex;

    [SerializeField] private LayerMask _passthroughSkyLayer;
    private int _passthroughSkyLayerIndex;

    [SerializeField] private List<GameObject> _transparentObjects;

    [SerializeField] private LayerMask _virtualTransparentLayer;
    private int _virtualTransparentLayerIndex;

    [SerializeField] private LayerMask _passthroughTransparentLayer;
    private int _passthroughTransparentLayerIndex;

    [SerializeField] private GameObject _passthroughSkyDome;
    [SerializeField] private GameObject _Portal;

    public Material stencilMaterial;
    public Material passthroughMaterial;

    private void Start()
    {
        _virtualWorldLayerIndex = (int)Mathf.Log(_virtualWorldLayer.value, 2);
        _passthroughWorldLayerIndex = (int)Mathf.Log(_passthroughWorldLayer.value, 2);
        _virtualSkyLayerIndex = (int)Mathf.Log(_virtualSkyLayer.value, 2);
        _passthroughSkyLayerIndex = (int)Mathf.Log(_passthroughSkyLayer.value, 2);
        _virtualTransparentLayerIndex = (int)Mathf.Log(_virtualTransparentLayer.value, 2);
        _passthroughTransparentLayerIndex = (int)Mathf.Log(_passthroughTransparentLayer.value, 2);
        _initialScale = transform.localScale;
        
    }
    
    
    private void Update()
    {
        if (Input.GetKeyDown(KeyCode.Space))
        {
            ToggleLayers();
        }
    }

    public void ToggleLayers()
    {
        _isInVirtualWorld = !_isInVirtualWorld;
        if (_isInVirtualWorld)
        {
            ChangeLayers(_virtualSkyLayerIndex, _virtualWorldLayerIndex);
            _passthroughSkyDome.layer = _virtualSkyLayerIndex;
            foreach (GameObject obj in _transparentObjects)
            {
                obj.layer = _virtualTransparentLayerIndex;
            }
        }
        else
        { 
            ChangeLayers(_virtualWorldLayerIndex, _virtualSkyLayerIndex);
            _passthroughSkyDome.layer = _virtualWorldLayerIndex;
            foreach (GameObject obj in _transparentObjects)
            {
                obj.layer = _passthroughTransparentLayerIndex;
            }
        }
        Debug.Log("ToggleLayer called");
    }

    public void TogglePortalWindow()
    {
        Debug.Log("TogglePortalWindow called");
        _Portal.SetActive(true);
        _Portal.layer = _isInVirtualWorld ? _virtualWorldLayerIndex : _virtualSkyLayerIndex;
        _Portal.GetComponent<MeshRenderer>().material = stencilMaterial;
    }

    // Place-holder linear search. Should cache objects later.
    void ChangeLayers(int fromLayer, int toLayer)
    {
        GameObject[] allObjects = FindObjectsOfType<GameObject>();

        foreach (GameObject obj in allObjects)
        {
            if (obj.layer == fromLayer)
            {
                obj.layer = toLayer;
            }
        }
    }

    public void TogglePortalOpen()
    {
        StartCoroutine(TogglePortalOpenRoutine());
    }

    IEnumerator TogglePortalOpenRoutine()
    {
        if(!_isOpen)
        {
            foreach(Transform child in transform)
            {
                child.gameObject.SetActive(true);
            }
        }

        transform.DOScale(_isOpen ? Vector3.zero : _initialScale, 0.4f);
        yield return new WaitForSeconds(1);

        if(_isOpen)
        {
            foreach(Transform child in transform)
            {
                child.gameObject.SetActive(false);
            }
        }

        _isOpen = !_isOpen;
    }
    
}

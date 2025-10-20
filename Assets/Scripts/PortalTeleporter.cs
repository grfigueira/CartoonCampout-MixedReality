using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;
using UnityEngine.Serialization;

public class PortalTeleporter : MonoBehaviour
{
    private PortalManager _portalManager;
    public Transform headsetCamera;
    public Transform leftEye;
    public Transform rightEye;
    
    private bool _wasInFrontL;
    private bool _hasCollided;
    private bool _wasInFrontR;

    //private bool _eyesInBetween;
    
    void Start()
    {
        _portalManager = transform.parent.GetComponent<PortalManager>();
        //_eyesInBetween = false;
    }
    
    void LateUpdate()
    {
        WhileCameraInPortal();
    }
    
    bool IsInFront(Transform device)
    {
        Camera cam = device.GetComponent<Camera>();
        if (cam == null)
            return false;
        Vector3 worldPos = device.position + device.forward * cam.nearClipPlane;
        Vector3 toPoint = worldPos - transform.position;
        float dot = Vector3.Dot(toPoint, transform.forward);
        return dot > 0f;
    }
    
    private void OnTriggerEnter(Collider other)
    {
        if (other.CompareTag("Portal"))
        {
            _wasInFrontL = IsInFront(headsetCamera);
            //_wasInFrontR = IsInFront(rightEye);
            _hasCollided = true;
        }
    }
    
    private void OnTriggerExit(Collider other)
    {
        if (other.CompareTag("Portal"))
        {
            _hasCollided = false;
        }
    }

    void WhileCameraInPortal()
    {
        if (!_hasCollided)
            return;
        bool isInFrontL = IsInFront(headsetCamera);
        //bool isInFrontR = IsInFront(rightEye);
        if (_wasInFrontL != isInFrontL) //|| _wasInFrontR != isInFrontR)
        {
            _portalManager.ToggleLayers();
            //_portalManager.TogglePortalWindow();
            //if (!_eyesInBetween)
            //{
            //    _portalManager.ToggleLayers();
            //    _eyesInBetween = true;
            //}
            //else
            //{
            //    _portalManager.TogglePortalWindow();
            //    _eyesInBetween = false;
            //}
        }
        
        _wasInFrontL = isInFrontL;
        //_wasInFrontR = isInFrontR;
    }

}

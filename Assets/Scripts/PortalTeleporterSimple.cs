using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.XR;

public class PortalTeleporterSimple : MonoBehaviour
{
    private Transform _portalHolder;
    public Transform device;

    public Transform leftPanel;
    public Transform rightPanel;

    private bool _checkBack;

    private void Start()
    {
        _portalHolder = transform.parent;
        _checkBack = false;
    }

    private void Update()
    {
        //if(ShouldCheckPortalFlip() && IsInFront(device)){
        //    Debug.Log("Flipping OUTSIDE");
        //    _portalHolder.Rotate(0, 180, 0);
        //}
    }

    private void OnTriggerEnter(Collider other)
    {
        if (other.CompareTag("Portal"))
        {
            Debug.Log("Flipping INSIDE");
            _portalHolder.GetComponent<PortalManager>().ToggleLayers();
            _portalHolder.Rotate(0, 180, 0);
        }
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

    bool ShouldCheckPortalFlip(){

        Vector3 toLeftPanel = leftPanel.position - device.position;
        Vector3 toRightPanel = rightPanel.position - device.position;

        float dotLeft = Vector3.Dot(toLeftPanel, device.right);

        if (dotLeft > 0f){
            Debug.DrawRay(device.position, toLeftPanel, Color.green);
            Debug.DrawRay(device.position, device.right, Color.green);
        } else {
            Debug.DrawRay(device.position, toLeftPanel, Color.red);
            Debug.DrawRay(device.position, device.right, Color.red);
        }

        float dotRight = Vector3.Dot(toRightPanel, device.right);

        if (dotRight < 0f){
            Debug.DrawRay(device.position, toRightPanel, Color.green);
            Debug.DrawRay(device.position, device.right, Color.green);
        } else {
            Debug.DrawRay(device.position, toRightPanel, Color.red);
            Debug.DrawRay(device.position, device.right, Color.red);
        }

        _checkBack= !_checkBack;

        if(_checkBack){
            return dotLeft > 0f || dotRight < 0f;
        }
        else{
            return dotLeft < 0f || dotRight > 0f;
        }

    }
}

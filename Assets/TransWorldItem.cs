using System.Collections;
using System.Collections.Generic;
using Unity.VisualScripting;
using UnityEngine;
using UnityEngine.Serialization;

public class TransWorldItem : MonoBehaviour
{
    
    private bool _isInVirtualWorld = true;
    
    [SerializeField] private LayerMask virtualWorldLayer;
    private int _virtualWorldLayerIndex;
    
    private int _defaultLayerIndex;
    
    private void Start()
    {
        _virtualWorldLayerIndex = (int)Mathf.Log(virtualWorldLayer.value, 2);
        _defaultLayerIndex = gameObject.layer;
    }
    
    void OnTriggerEnter(Collider other){
        if(other.CompareTag("PortalCollider")){
            _isInVirtualWorld = !_isInVirtualWorld;
            if (_isInVirtualWorld)
            {
                ChangeLayer(gameObject, 6);
            }
            else
            {
                ChangeLayer(gameObject, _defaultLayerIndex);
            }
        }
    }
    
    private void ChangeLayer(GameObject obj, int layerIndex){
        obj.layer = layerIndex;
        foreach(Transform child in obj.transform){
            ChangeLayer(child.gameObject, layerIndex);
        }
    }
}

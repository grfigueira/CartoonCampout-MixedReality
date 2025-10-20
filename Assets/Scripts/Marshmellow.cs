using System.Collections;
using System.Collections.Generic;
using DG.Tweening;
using UnityEngine;

public class Marshmellow : MonoBehaviour
{
    private MeshRenderer _meshRenderer;
    private Vector3 _initialScale;
    private Material _regularMaterial;

    private float _currentCookingTime = 0f;
    private bool _inCookingArea = false;
    private bool _readyToEat = false;

    [SerializeField, Range(0, int.MaxValue)] private float _cookingTime = 5f;
    [SerializeField] private Material _cookedMaterial;
    [SerializeField] private AudioClip _cookFinishSound;
    [SerializeField] private AudioClip _eatSound;

    private void Start()
    {
        _meshRenderer = GetComponent<MeshRenderer>();
        _initialScale = transform.localScale;
        _regularMaterial = _meshRenderer.material;
        StartCoroutine(MarshmellowRoutine());
    }

    public void SetInCookingArea(bool inCookingArea)
    {
        _inCookingArea = inCookingArea;
    }

    private IEnumerator MarshmellowRoutine()
    {
        while (true)
        {
            if (_inCookingArea && !_readyToEat)
            {
                _currentCookingTime += Time.deltaTime;
                if (_currentCookingTime >= _cookingTime)
                {
                    _meshRenderer.material = _cookedMaterial;
                    AudioSource.PlayClipAtPoint(_cookFinishSound, transform.position);
                    _readyToEat = true;
                    _currentCookingTime = 0f;
                }
                yield return null;
            }
            else
            {
                yield return null;
            }
        }
    }

    public void EatMarhmellow(){
        if(!_readyToEat) return;
        StartCoroutine(EatMarhmellowRoutine());
    }

    private IEnumerator EatMarhmellowRoutine()
    {
        _meshRenderer.enabled = false;
        transform.localScale = Vector3.zero;
        AudioSource.PlayClipAtPoint(_eatSound, transform.position);

        yield return new WaitForSeconds(1f);

        _meshRenderer.material = _regularMaterial;
        _meshRenderer.enabled = true;
        transform.DOScale(_initialScale, 0.3f);
        _readyToEat = false;
    }

    void OnTriggerEnter(Collider other)
    {
        if(other.CompareTag("EatCollider")){
            EatMarhmellow();
        }
    }

}

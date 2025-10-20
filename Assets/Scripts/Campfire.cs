using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class Campfire : MonoBehaviour
{
    private void OnTriggerEnter(Collider other)
    {
        if (other.GetComponent<Marshmellow>() != null)
        {
            Marshmellow marshmellow = other.GetComponent<Marshmellow>();
            marshmellow.SetInCookingArea(true);
        }
    }

    private void OnTriggerExit(Collider other)
    {
        if (other.GetComponent<Marshmellow>() != null)
        {
            Marshmellow marshmellow = other.GetComponent<Marshmellow>();
            marshmellow.SetInCookingArea(false);
        }
    }
}

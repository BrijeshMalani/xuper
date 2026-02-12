package com.peliculastv.info.xupertv

import android.view.LayoutInflater
import android.widget.*
import com.google.android.gms.ads.nativead.NativeAd
import com.google.android.gms.ads.nativead.NativeAdView
import io.flutter.plugins.googlemobileads.GoogleMobileAdsPlugin
import com.peliculastv.info.xupertv.R

class SmallNativeFactory(
    private val inflater: LayoutInflater
) : GoogleMobileAdsPlugin.NativeAdFactory {

    override fun createNativeAd(
        nativeAd: NativeAd,
        customOptions: MutableMap<String, Any>?
    ): NativeAdView {

        val adView = inflater.inflate(
            R.layout.native_ad_small,
            null
        ) as NativeAdView

//        adView.mediaView = adView.findViewById(R.id.ad_media)
        adView.headlineView = adView.findViewById(R.id.ad_headline)
        adView.bodyView = adView.findViewById(R.id.ad_body)
        adView.iconView = adView.findViewById(R.id.ad_icon)
        adView.callToActionView = adView.findViewById(R.id.ad_cta)
        adView.starRatingView = adView.findViewById(R.id.ad_rating)

        // Set headline safely
        (adView.headlineView as? TextView)?.text = nativeAd.headline

        // Set body safely
        (adView.bodyView as? TextView)?.text = nativeAd.body

        // Set call to action safely
        (adView.callToActionView as? Button)?.text = nativeAd.callToAction

        // Set icon safely
        nativeAd.icon?.drawable?.let {
            (adView.iconView as? ImageView)?.setImageDrawable(it)
        }

        // Set rating safely
        nativeAd.starRating?.let { rating ->
            (adView.starRatingView as? RatingBar)?.rating = rating.toFloat()
        }

        adView.setNativeAd(nativeAd)
        return adView
    }
}

